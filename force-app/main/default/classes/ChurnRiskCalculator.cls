/**
 * Churn Risk Calculator
 * Calculates churn risk scores based on Salesforce utilization and engagement indicators.
 * Tracks sales team login activity to measure Salesforce adoption and identify underutilization.
 * OPTIMIZED: Bulkified to avoid SOQL query limits
 */
public with sharing class ChurnRiskCalculator {
    
    public class ChurnRiskResult {
        @AuraEnabled public Decimal overallRiskScore { get; set; }
        @AuraEnabled public String overallRiskLevel { get; set; }
        @AuraEnabled public Integer totalCustomers { get; set; }
        @AuraEnabled public Integer highRiskCount { get; set; }
        @AuraEnabled public Integer mediumRiskCount { get; set; }
        @AuraEnabled public Integer lowRiskCount { get; set; }
        @AuraEnabled public List<CustomerRiskDetail> customerDetails { get; set; }
    }
    
    public class CustomerRiskDetail {
        @AuraEnabled public String accountId { get; set; }
        @AuraEnabled public String accountName { get; set; }
        @AuraEnabled public Decimal riskScore { get; set; }
        @AuraEnabled public String riskLevel { get; set; }
        @AuraEnabled public List<String> riskFactors { get; set; }
    }
    
    /**
     * Calculate overall churn risk across all customers (BULKIFIED)
     */
    public static ChurnRiskResult calculateOverallChurnRisk(Integer limitCount) {
        ChurnRiskResult result = new ChurnRiskResult();
        
        Integer maxAccounts = limitCount != null ? limitCount : 200;
        
        // Get all accounts - 1 query
        List<Account> accounts = [
            SELECT Id, Name, AnnualRevenue, Customer_Tier__c
            FROM Account
            ORDER BY Name
            LIMIT :maxAccounts
        ];
        
        if (accounts.isEmpty()) {
            result.totalCustomers = 0;
            result.overallRiskScore = 0;
            result.overallRiskLevel = 'Low';
            result.highRiskCount = 0;
            result.mediumRiskCount = 0;
            result.lowRiskCount = 0;
            result.customerDetails = new List<CustomerRiskDetail>();
            return result;
        }
        
        Set<Id> accountIds = new Set<Id>();
        for (Account acc : accounts) {
            accountIds.add(acc.Id);
        }
        
        // Bulk fetch all metrics - 2 queries total (instead of 2 per account)
        Map<Id, List<CustomerSuccessMetric__c>> metricsByAccount = getMetricsByAccount(accountIds);
        
        // Bulk fetch all cases - 1 query (instead of 1 per account)
        Map<Id, Integer> unresolvedCasesByAccount = getUnresolvedCasesByAccount(accountIds);
        
        // Process all accounts in memory (no more queries)
        List<CustomerRiskDetail> customerDetails = new List<CustomerRiskDetail>();
        Integer totalRiskScore = 0;
        Integer highRisk = 0;
        Integer mediumRisk = 0;
        Integer lowRisk = 0;
        
        for (Account acc : accounts) {
            CustomerRiskDetail detail = calculateCustomerChurnRiskBulk(
                acc, 
                metricsByAccount.get(acc.Id), 
                unresolvedCasesByAccount.get(acc.Id)
            );
            customerDetails.add(detail);
            
            totalRiskScore += Integer.valueOf(detail.riskScore);
            
            if (detail.riskLevel == 'High') {
                highRisk++;
            } else if (detail.riskLevel == 'Medium') {
                mediumRisk++;
            } else {
                lowRisk++;
            }
        }
        
        // Calculate overall risk score
        result.overallRiskScore = (Decimal.valueOf(totalRiskScore) / accounts.size()).setScale(0);
        result.overallRiskLevel = getRiskLevel(result.overallRiskScore);
        result.highRiskCount = highRisk;
        result.mediumRiskCount = mediumRisk;
        result.lowRiskCount = lowRisk;
        result.totalCustomers = accounts.size();
        
        // Sort by risk score descending and limit to top 10
        customerDetails.sort(new RiskDetailComparator());
        List<CustomerRiskDetail> topCustomers = new List<CustomerRiskDetail>();
        for (Integer i = 0; i < Math.min(10, customerDetails.size()); i++) {
            topCustomers.add(customerDetails[i]);
        }
        result.customerDetails = topCustomers;
        
        return result;
    }
    
    /**
     * Calculate churn risk for a specific customer (single account version)
     */
    public static CustomerRiskDetail calculateCustomerChurnRisk(Id accountId) {
        Account acc = [SELECT Id, Name FROM Account WHERE Id = :accountId LIMIT 1];
        
        Set<Id> accountIds = new Set<Id>{accountId};
        Map<Id, List<CustomerSuccessMetric__c>> metricsByAccount = getMetricsByAccount(accountIds);
        Map<Id, Integer> unresolvedCasesByAccount = getUnresolvedCasesByAccount(accountIds);
        
        return calculateCustomerChurnRiskBulk(
            acc, 
            metricsByAccount.get(accountId), 
            unresolvedCasesByAccount.get(accountId)
        );
    }
    
    /**
     * Bulkified version - calculates risk using pre-fetched data
     */
    private static CustomerRiskDetail calculateCustomerChurnRiskBulk(
        Account acc, 
        List<CustomerSuccessMetric__c> metrics, 
        Integer unresolvedCaseCount
    ) {
        CustomerRiskDetail detail = new CustomerRiskDetail();
        detail.accountId = acc.Id;
        detail.accountName = acc.Name;
        detail.riskFactors = new List<String>();
        
        Decimal riskScore = 0;
        
        // Factor 1: Sales team login activity drop (measures Salesforce utilization)
        // A drop indicates the sales team is using Salesforce less, which means underutilization
        Decimal loginDropRisk = calculateLoginDropRiskBulk(metrics);
        riskScore += loginDropRisk;
        if (loginDropRisk >= 40) {
            detail.riskFactors.add('Significant drop in sales team login activity (>20% month-over-month) - Salesforce underutilization risk');
        }
        
        // Factor 2: Unresolved tickets (>3 = high risk indicator)
        Decimal ticketRisk = calculateUnresolvedTicketRiskBulk(unresolvedCaseCount);
        riskScore += ticketRisk;
        if (ticketRisk >= 30) {
            detail.riskFactors.add('High number of unresolved support tickets (>3)');
        }
        
        // Factor 3: Engagement score (<50 = high risk indicator)
        Decimal engagementRisk = calculateEngagementRiskBulk(metrics);
        riskScore += engagementRisk;
        if (engagementRisk >= 30) {
            detail.riskFactors.add('Low engagement score (<50)');
        }
        
        // Cap at 100
        detail.riskScore = riskScore > 100 ? 100 : riskScore.setScale(0);
        detail.riskLevel = getRiskLevel(detail.riskScore);
        
        return detail;
    }
    
    /**
     * Bulk fetch metrics for all accounts - 2 queries total
     */
    private static Map<Id, List<CustomerSuccessMetric__c>> getMetricsByAccount(Set<Id> accountIds) {
        Map<Id, List<CustomerSuccessMetric__c>> metricsMap = new Map<Id, List<CustomerSuccessMetric__c>>();
        
        // Initialize map
        for (Id accId : accountIds) {
            metricsMap.put(accId, new List<CustomerSuccessMetric__c>());
        }
        
        // Fetch all metrics for all accounts in one query
        List<CustomerSuccessMetric__c> allMetrics = [
            SELECT Account__c, Login_Count__c, Metric_Date__c, Engagement_Score__c
            FROM CustomerSuccessMetric__c
            WHERE Account__c IN :accountIds
            ORDER BY Account__c, Metric_Date__c DESC
        ];
        
        // Group by account
        for (CustomerSuccessMetric__c metric : allMetrics) {
            if (metricsMap.containsKey(metric.Account__c)) {
                metricsMap.get(metric.Account__c).add(metric);
            }
        }
        
        return metricsMap;
    }
    
    /**
     * Bulk fetch unresolved cases for all accounts - 1 query total
     */
    private static Map<Id, Integer> getUnresolvedCasesByAccount(Set<Id> accountIds) {
        Map<Id, Integer> caseCountMap = new Map<Id, Integer>();
        
        // Initialize map
        for (Id accId : accountIds) {
            caseCountMap.put(accId, 0);
        }
        
        // Aggregate cases in one query
        List<AggregateResult> results = [
            SELECT AccountId, COUNT(Id) caseCount
            FROM Case
            WHERE AccountId IN :accountIds
            AND Status != 'Closed'
            GROUP BY AccountId
        ];
        
        for (AggregateResult ar : results) {
            Id accId = (Id)ar.get('AccountId');
            Integer count = (Integer)ar.get('caseCount');
            caseCountMap.put(accId, count);
        }
        
        return caseCountMap;
    }
    
    /**
     * Calculate risk based on sales team login activity drop (using pre-fetched metrics)
     * Login_Count__c represents sales team login activity to Salesforce.
     * A drop indicates declining Salesforce utilization, which is a risk indicator.
     * Business meaning: If sales team stops logging in, Salesforce licenses are underutilized.
     */
    private static Decimal calculateLoginDropRiskBulk(List<CustomerSuccessMetric__c> metrics) {
        if (metrics == null || metrics.size() < 2) {
            return 0;
        }
        
        // Sort by date descending (most recent first)
        List<CustomerSuccessMetric__c> sortedMetrics = new List<CustomerSuccessMetric__c>(metrics);
        sortedMetrics.sort(new MetricDateComparator());
        
        // Login_Count__c = sales team login activity (how many times sales team logged into Salesforce)
        Decimal currentMonth = sortedMetrics[0].Login_Count__c != null ? sortedMetrics[0].Login_Count__c : 0;
        Decimal previousMonth = sortedMetrics.size() >= 2 && sortedMetrics[1].Login_Count__c != null ? sortedMetrics[1].Login_Count__c : 0;
        
        if (previousMonth == 0 || currentMonth == 0) {
            return 0;
        }
        
        Decimal percentChange = ((currentMonth - previousMonth) / previousMonth) * 100;
        
        // Risk scoring: 20%+ drop = 40 points (high risk - significant underutilization)
        // 10-20% drop = 20 points (medium risk - declining utilization)
        // 0-10% drop = 10 points (low risk - slight decline)
        if (percentChange <= -20) {
            return 40;
        } else if (percentChange <= -10) {
            return 20;
        } else if (percentChange <= 0) {
            return 10;
        }
        
        return 0;
    }
    
    /**
     * Calculate risk based on unresolved tickets (using pre-fetched count)
     */
    private static Decimal calculateUnresolvedTicketRiskBulk(Integer unresolvedCount) {
        if (unresolvedCount == null) {
            unresolvedCount = 0;
        }
        
        // >3 tickets = 30 points, 2-3 tickets = 20 points, 1 ticket = 10 points
        if (unresolvedCount > 3) {
            return 30;
        } else if (unresolvedCount >= 2) {
            return 20;
        } else if (unresolvedCount == 1) {
            return 10;
        }
        
        return 0;
    }
    
    /**
     * Calculate risk based on engagement score (using pre-fetched metrics)
     */
    private static Decimal calculateEngagementRiskBulk(List<CustomerSuccessMetric__c> metrics) {
        if (metrics == null || metrics.isEmpty()) {
            return 30; // No data = risk
        }
        
        // Sort by date descending and get most recent
        List<CustomerSuccessMetric__c> sortedMetrics = new List<CustomerSuccessMetric__c>(metrics);
        sortedMetrics.sort(new MetricDateComparator());
        
        Decimal engagementScore = sortedMetrics[0].Engagement_Score__c != null ? sortedMetrics[0].Engagement_Score__c : 0;
        
        if (engagementScore == 0) {
            return 30; // No data = risk
        }
        
        // <50 = 30 points, 50-70 = 15 points
        if (engagementScore < 50) {
            return 30;
        } else if (engagementScore < 70) {
            return 15;
        }
        
        return 0;
    }
    
    /**
     * Get risk level based on score
     */
    private static String getRiskLevel(Decimal score) {
        if (score >= 70) {
            return 'High';
        } else if (score >= 40) {
            return 'Medium';
        } else {
            return 'Low';
        }
    }
    
    /**
     * Comparator for sorting risk details by score
     */
    private class RiskDetailComparator implements Comparator<CustomerRiskDetail> {
        public Integer compare(CustomerRiskDetail d1, CustomerRiskDetail d2) {
            if (d1.riskScore > d2.riskScore) {
                return -1;
            } else if (d1.riskScore < d2.riskScore) {
                return 1;
            }
            return 0;
        }
    }
    
    /**
     * Comparator for sorting metrics by date
     */
    private class MetricDateComparator implements Comparator<CustomerSuccessMetric__c> {
        public Integer compare(CustomerSuccessMetric__c m1, CustomerSuccessMetric__c m2) {
            if (m1.Metric_Date__c > m2.Metric_Date__c) {
                return -1; // More recent first
            } else if (m1.Metric_Date__c < m2.Metric_Date__c) {
                return 1;
            }
            return 0;
        }
    }
}
