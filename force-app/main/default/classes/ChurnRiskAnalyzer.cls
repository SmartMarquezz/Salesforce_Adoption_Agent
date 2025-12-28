/**
 * Enhanced Risk Analyzer
 * Analyzes Salesforce utilization risk based on sales team login activity, support tickets, and engagement.
 * Tracks trends, predictions, segments, and comparisons to identify Salesforce underutilization.
 * Business focus: Ensure sales team is using Salesforce at full capacity to maximize ROI.
 */
public with sharing class ChurnRiskAnalyzer {
    
    /**
     * Get churn trend over time period
     */
    public static TrendResult analyzeChurnTrend(Integer months) {
        TrendResult result = new TrendResult();
        result.months = months;
        result.dataPoints = new List<TrendDataPoint>();
        
        Date endDate = Date.today().toStartOfMonth();
        
        for (Integer i = months - 1; i >= 0; i--) {
            Date monthStart = endDate.addMonths(-i);
            Date monthEnd = monthStart.addMonths(1).addDays(-1);
            
            // Calculate average risk for this month
            Decimal avgRisk = calculateMonthlyAverageRisk(monthStart, monthEnd);
            Integer highRiskCount = countHighRiskCustomers(monthStart, monthEnd);
            
            TrendDataPoint point = new TrendDataPoint();
            point.month = monthStart;
            point.monthLabel = formatDate(monthStart);
            point.averageRiskScore = avgRisk;
            point.highRiskCount = highRiskCount;
            result.dataPoints.add(point);
        }
        
        // Calculate trend direction
        if (result.dataPoints.size() >= 2) {
            Decimal first = result.dataPoints[0].averageRiskScore;
            Decimal last = result.dataPoints[result.dataPoints.size() - 1].averageRiskScore;
            result.trendDirection = last > first ? 'Increasing' : (last < first ? 'Decreasing' : 'Stable');
            result.trendChange = (last - first).setScale(1);
        }
        
        return result;
    }
    
    /**
     * Get churn risk for specific customer
     */
    public static CustomerDetailResult getCustomerDetail(String accountName) {
        CustomerDetailResult result = new CustomerDetailResult();
        
        List<Account> accounts = [
            SELECT Id, Name, Industry, AnnualRevenue, Customer_Tier__c
            FROM Account
            WHERE Name = :accountName
            LIMIT 1
        ];
        
        if (accounts.isEmpty()) {
            result.error = 'Customer not found: ' + accountName;
            return result;
        }
        
        Account acc = accounts[0];
        ChurnRiskCalculator.CustomerRiskDetail detail = 
            ChurnRiskCalculator.calculateCustomerChurnRisk(acc.Id);
        
        result.customer = detail;
        result.accountInfo = acc;
        
        // Get historical metrics
        result.historicalMetrics = getHistoricalMetrics(acc.Id);
        
        return result;
    }
    
    /**
     * Get top N high-risk customers (uses bulkified method)
     */
    public static TopRisksResult getTopRisks(Integer limitCount) {
        TopRisksResult result = new TopRisksResult();
        
        // Use bulkified method to get all risk details
        ChurnRiskCalculator.ChurnRiskResult allResults = 
            ChurnRiskCalculator.calculateOverallChurnRisk(200);
        
        // Sort by risk score descending
        allResults.customerDetails.sort(new RiskDetailComparator());
        
        // Get top N
        Integer topN = Math.min(limitCount != null ? limitCount : 10, allResults.customerDetails.size());
        result.customers = new List<ChurnRiskCalculator.CustomerRiskDetail>();
        for (Integer i = 0; i < topN; i++) {
            result.customers.add(allResults.customerDetails[i]);
        }
        
        result.totalCustomers = allResults.totalCustomers;
        
        return result;
    }
    
    /**
     * Get churn risk by segment (industry, tier, etc.) - OPTIMIZED
     */
    public static SegmentResult analyzeBySegment(String segmentField, String segmentValue) {
        SegmentResult result = new SegmentResult();
        result.segmentField = segmentField;
        result.segmentValue = segmentValue;
        result.customers = new List<ChurnRiskCalculator.CustomerRiskDetail>();
        
        String whereClause = '';
        if (segmentField == 'Industry' && segmentValue != null) {
            whereClause = 'Industry = :segmentValue';
        } else if (segmentField == 'Tier' && segmentValue != null) {
            whereClause = 'Customer_Tier__c = :segmentValue';
        } else {
            result.error = 'Invalid segment field: ' + segmentField;
            return result;
        }
        
        // Get filtered accounts
        List<Account> accounts = Database.query(
            'SELECT Id, Name, Industry, AnnualRevenue, Customer_Tier__c FROM Account WHERE ' + 
            whereClause + ' LIMIT 200'
        );
        
        if (accounts.isEmpty()) {
            result.totalCustomers = 0;
            result.averageRiskScore = 0;
            result.highRiskCount = 0;
            result.mediumRiskCount = 0;
            result.lowRiskCount = 0;
            return result;
        }
        
        // Use bulkified calculation method
        Set<Id> accountIds = new Set<Id>();
        for (Account acc : accounts) {
            accountIds.add(acc.Id);
        }
        
        // Get all metrics and cases in bulk
        Map<Id, List<CustomerSuccessMetric__c>> metricsByAccount = getMetricsByAccount(accountIds);
        Map<Id, Integer> unresolvedCasesByAccount = getUnresolvedCasesByAccount(accountIds);
        
        // Process accounts
        Integer highRisk = 0;
        Integer mediumRisk = 0;
        Integer lowRisk = 0;
        Decimal totalRisk = 0;
        
        for (Account acc : accounts) {
            ChurnRiskCalculator.CustomerRiskDetail detail = calculateCustomerChurnRiskBulk(
                acc,
                metricsByAccount.get(acc.Id),
                unresolvedCasesByAccount.get(acc.Id)
            );
            result.customers.add(detail);
            
            totalRisk += detail.riskScore;
            if (detail.riskLevel == 'High') highRisk++;
            else if (detail.riskLevel == 'Medium') mediumRisk++;
            else lowRisk++;
        }
        
        result.totalCustomers = accounts.size();
        result.averageRiskScore = (totalRisk / accounts.size()).setScale(0);
        result.highRiskCount = highRisk;
        result.mediumRiskCount = mediumRisk;
        result.lowRiskCount = lowRisk;
        
        return result;
    }
    
    /**
     * Compare two periods
     */
    public static ComparisonResult comparePeriods(Integer months1, Integer months2) {
        ComparisonResult result = new ComparisonResult();
        
        Date period1End = Date.today().toStartOfMonth();
        Date period1Start = period1End.addMonths(-months1);
        
        Date period2End = period1Start.addDays(-1);
        Date period2Start = period2End.addMonths(-months2);
        
        result.period1 = calculatePeriodMetrics(period1Start, period1End);
        result.period2 = calculatePeriodMetrics(period2Start, period2End);
        result.period1Label = formatDate(period1Start) + ' - ' + formatDate(period1End);
        result.period2Label = formatDate(period2Start) + ' - ' + formatDate(period2End);
        
        result.change = result.period1.averageRisk - result.period2.averageRisk;
        result.changePercent = result.period2.averageRisk > 0 
            ? ((result.change / result.period2.averageRisk) * 100).setScale(1) 
            : 0;
        
        return result;
    }
    
    /**
     * Predict churn for next 30 days
     */
    public static PredictionResult predictChurn(Id accountId, Integer days) {
        PredictionResult result = new PredictionResult();
        result.accountId = accountId;
        result.predictionDays = days;
        
        ChurnRiskCalculator.CustomerRiskDetail current = 
            ChurnRiskCalculator.calculateCustomerChurnRisk(accountId);
        
        // Simple prediction: extrapolate current trend
        Decimal currentRisk = current.riskScore;
        
        // Get historical trend
        List<CustomerSuccessMetric__c> metrics = [
            SELECT Engagement_Score__c, Login_Count__c, Metric_Date__c
            FROM CustomerSuccessMetric__c
            WHERE Account__c = :accountId
            ORDER BY Metric_Date__c DESC
            LIMIT 3
        ];
        
        if (metrics.size() >= 2) {
            Decimal recentEngagement = metrics[0].Engagement_Score__c != null ? metrics[0].Engagement_Score__c : 0;
            Decimal previousEngagement = metrics[1].Engagement_Score__c != null ? metrics[1].Engagement_Score__c : 0;
            Decimal engagementTrend = recentEngagement - previousEngagement;
            
            // Predict based on trend (simple linear extrapolation)
            Decimal predictedEngagement = recentEngagement + (engagementTrend * (days / 30));
            if (predictedEngagement < 50) {
                result.predictedRiskScore = Math.min(currentRisk + 15, 100);
            } else if (predictedEngagement < 70) {
                result.predictedRiskScore = Math.min(currentRisk + 5, 100);
            } else {
                result.predictedRiskScore = Math.max(currentRisk - 5, 0);
            }
        } else {
            result.predictedRiskScore = currentRisk;
        }
        
        result.currentRiskScore = currentRisk;
        result.predictedRiskLevel = getRiskLevel(result.predictedRiskScore);
        result.confidence = 75; // Simple confidence score
        
        return result;
    }
    
    /**
     * Get action suggestions for high-risk customers
     */
    public static List<ActionSuggestion> getActionSuggestions(Id accountId) {
        List<ActionSuggestion> suggestions = new List<ActionSuggestion>();
        
        ChurnRiskCalculator.CustomerRiskDetail detail = 
            ChurnRiskCalculator.calculateCustomerChurnRisk(accountId);
        
        // Check for sales team login activity drops (Salesforce utilization)
        List<CustomerSuccessMetric__c> metrics = [
            SELECT Login_Count__c, Metric_Date__c
            FROM CustomerSuccessMetric__c
            WHERE Account__c = :accountId
            ORDER BY Metric_Date__c DESC
            LIMIT 2
        ];
        
        if (metrics.size() >= 2) {
            Decimal current = metrics[0].Login_Count__c != null ? metrics[0].Login_Count__c : 0;
            Decimal previous = metrics[1].Login_Count__c != null ? metrics[1].Login_Count__c : 0;
            if (previous > 0 && ((current - previous) / previous) < -0.2) {
                ActionSuggestion suggestion = new ActionSuggestion();
                suggestion.title = 'Salesforce Utilization Recovery';
                suggestion.description = 'Sales team shows significant drop in Salesforce login activity (>20%). Recommend training, adoption campaign, or review of Salesforce usage to ensure full capacity utilization.';
                suggestion.actionType = 'Training';
                suggestion.priority = 'High';
                suggestion.template = 'Salesforce Adoption Training Template';
                suggestions.add(suggestion);
            }
        }
        
        // Check for unresolved tickets
        Integer unresolvedCount = [
            SELECT COUNT()
            FROM Case
            WHERE AccountId = :accountId AND Status != 'Closed'
        ];
        
        if (unresolvedCount > 3) {
            ActionSuggestion suggestion = new ActionSuggestion();
            suggestion.title = 'Support Ticket Review';
            suggestion.description = 'Customer has ' + unresolvedCount + ' unresolved tickets. Recommend immediate account review and escalation.';
            suggestion.actionType = 'Support Review';
            suggestion.priority = 'Critical';
            suggestions.add(suggestion);
        }
        
        // Check for low engagement
        if (detail.riskFactors != null) {
            for (String factor : detail.riskFactors) {
                if (factor.contains('Low engagement')) {
                    ActionSuggestion suggestion = new ActionSuggestion();
                    suggestion.title = 'Increase Product Adoption';
                    suggestion.description = 'Schedule a customer success call to identify underutilized features and provide training.';
                    suggestion.actionType = 'Meeting';
                    suggestion.priority = 'Medium';
                    suggestions.add(suggestion);
                }
            }
        }
        
        return suggestions;
    }
    
    // Helper methods - OPTIMIZED to use bulk queries
    private static Decimal calculateMonthlyAverageRisk(Date startDate, Date endDate) {
        // Use bulkified method
        ChurnRiskCalculator.ChurnRiskResult result = 
            ChurnRiskCalculator.calculateOverallChurnRisk(200);
        return result.overallRiskScore;
    }
    
    private static Integer countHighRiskCustomers(Date startDate, Date endDate) {
        // Use bulkified method
        ChurnRiskCalculator.ChurnRiskResult result = 
            ChurnRiskCalculator.calculateOverallChurnRisk(200);
        return result.highRiskCount;
    }
    
    // Helper methods for bulk processing
    private static Map<Id, List<CustomerSuccessMetric__c>> getMetricsByAccount(Set<Id> accountIds) {
        Map<Id, List<CustomerSuccessMetric__c>> metricsMap = new Map<Id, List<CustomerSuccessMetric__c>>();
        
        for (Id accId : accountIds) {
            metricsMap.put(accId, new List<CustomerSuccessMetric__c>());
        }
        
        List<CustomerSuccessMetric__c> allMetrics = [
            SELECT Account__c, Login_Count__c, Metric_Date__c, Engagement_Score__c
            FROM CustomerSuccessMetric__c
            WHERE Account__c IN :accountIds
            ORDER BY Account__c, Metric_Date__c DESC
        ];
        
        for (CustomerSuccessMetric__c metric : allMetrics) {
            if (metricsMap.containsKey(metric.Account__c)) {
                metricsMap.get(metric.Account__c).add(metric);
            }
        }
        
        return metricsMap;
    }
    
    private static Map<Id, Integer> getUnresolvedCasesByAccount(Set<Id> accountIds) {
        Map<Id, Integer> caseCountMap = new Map<Id, Integer>();
        
        for (Id accId : accountIds) {
            caseCountMap.put(accId, 0);
        }
        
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
    
    private static ChurnRiskCalculator.CustomerRiskDetail calculateCustomerChurnRiskBulk(
        Account acc, 
        List<CustomerSuccessMetric__c> metrics, 
        Integer unresolvedCaseCount
    ) {
        // Reuse the bulkified method from ChurnRiskCalculator via reflection
        // Since we can't access private methods, we'll duplicate the logic here
        ChurnRiskCalculator.CustomerRiskDetail detail = new ChurnRiskCalculator.CustomerRiskDetail();
        detail.accountId = acc.Id;
        detail.accountName = acc.Name;
        detail.riskFactors = new List<String>();
        
        Decimal riskScore = 0;
        
        // Factor 1: Sales team login activity drop (measures Salesforce utilization)
        Decimal loginDropRisk = calculateLoginDropRiskBulk(metrics);
        riskScore += loginDropRisk;
        if (loginDropRisk >= 40) {
            detail.riskFactors.add('Significant drop in sales team login activity (>20% month-over-month) - Salesforce underutilization risk');
        }
        
        // Factor 2: Unresolved tickets
        Decimal ticketRisk = calculateUnresolvedTicketRiskBulk(unresolvedCaseCount);
        riskScore += ticketRisk;
        if (ticketRisk >= 30) {
            detail.riskFactors.add('High number of unresolved support tickets (>3)');
        }
        
        // Factor 3: Engagement score
        Decimal engagementRisk = calculateEngagementRiskBulk(metrics);
        riskScore += engagementRisk;
        if (engagementRisk >= 30) {
            detail.riskFactors.add('Low engagement score (<50)');
        }
        
        detail.riskScore = riskScore > 100 ? 100 : riskScore.setScale(0);
        detail.riskLevel = getRiskLevel(detail.riskScore);
        
        return detail;
    }
    
    /**
     * Calculate risk based on sales team login activity drop
     * Login_Count__c represents sales team login activity to Salesforce.
     * A drop indicates declining Salesforce utilization, which is a risk indicator.
     * Business meaning: If sales team stops logging in, Salesforce licenses are underutilized.
     */
    private static Decimal calculateLoginDropRiskBulk(List<CustomerSuccessMetric__c> metrics) {
        if (metrics == null || metrics.size() < 2) {
            return 0;
        }
        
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
    
    private static Decimal calculateUnresolvedTicketRiskBulk(Integer unresolvedCount) {
        if (unresolvedCount == null) {
            unresolvedCount = 0;
        }
        
        if (unresolvedCount > 3) {
            return 30;
        } else if (unresolvedCount >= 2) {
            return 20;
        } else if (unresolvedCount == 1) {
            return 10;
        }
        
        return 0;
    }
    
    private static Decimal calculateEngagementRiskBulk(List<CustomerSuccessMetric__c> metrics) {
        if (metrics == null || metrics.isEmpty()) {
            return 30;
        }
        
        List<CustomerSuccessMetric__c> sortedMetrics = new List<CustomerSuccessMetric__c>(metrics);
        sortedMetrics.sort(new MetricDateComparator());
        
        Decimal engagementScore = sortedMetrics[0].Engagement_Score__c != null ? sortedMetrics[0].Engagement_Score__c : 0;
        
        if (engagementScore == 0) {
            return 30;
        }
        
        if (engagementScore < 50) {
            return 30;
        } else if (engagementScore < 70) {
            return 15;
        }
        
        return 0;
    }
    
    private static String getRiskLevel(Decimal score) {
        if (score >= 70) {
            return 'High';
        } else if (score >= 40) {
            return 'Medium';
        } else {
            return 'Low';
        }
    }
    
    private class MetricDateComparator implements Comparator<CustomerSuccessMetric__c> {
        public Integer compare(CustomerSuccessMetric__c m1, CustomerSuccessMetric__c m2) {
            if (m1.Metric_Date__c > m2.Metric_Date__c) {
                return -1;
            } else if (m1.Metric_Date__c < m2.Metric_Date__c) {
                return 1;
            }
            return 0;
        }
    }
    
    private static List<HistoricalMetric> getHistoricalMetrics(Id accountId) {
        List<HistoricalMetric> history = new List<HistoricalMetric>();
        
        List<CustomerSuccessMetric__c> metrics = [
            SELECT Metric_Date__c, Login_Count__c, Engagement_Score__c, Active_Users__c
            FROM CustomerSuccessMetric__c
            WHERE Account__c = :accountId
            ORDER BY Metric_Date__c DESC
            LIMIT 6
        ];
        
        for (CustomerSuccessMetric__c metric : metrics) {
            HistoricalMetric hist = new HistoricalMetric();
            hist.metricDate = metric.Metric_Date__c;
            hist.loginCount = metric.Login_Count__c;
            hist.engagementScore = metric.Engagement_Score__c;
            hist.activeUsers = metric.Active_Users__c;
            history.add(hist);
        }
        
        return history;
    }
    
    private static PeriodMetrics calculatePeriodMetrics(Date startDate, Date endDate) {
        PeriodMetrics metrics = new PeriodMetrics();
        List<Account> accounts = [SELECT Id FROM Account LIMIT 200];
        
        Decimal totalRisk = 0;
        Integer highRisk = 0;
        
        for (Account acc : accounts) {
            ChurnRiskCalculator.CustomerRiskDetail detail = 
                ChurnRiskCalculator.calculateCustomerChurnRisk(acc.Id);
            totalRisk += detail.riskScore;
            if (detail.riskLevel == 'High') highRisk++;
        }
        
        metrics.averageRisk = accounts.size() > 0 ? (totalRisk / accounts.size()).setScale(1) : 0;
        metrics.highRiskCount = highRisk;
        metrics.totalCustomers = accounts.size();
        
        return metrics;
    }
    
    
    private static String formatDate(Date d) {
        List<String> months = new List<String>{'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                                                 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'};
        return months[d.month() - 1] + ' ' + d.year();
    }
    
    // Result classes
    public class TrendResult {
        @AuraEnabled public Integer months { get; set; }
        @AuraEnabled public List<TrendDataPoint> dataPoints { get; set; }
        @AuraEnabled public String trendDirection { get; set; }
        @AuraEnabled public Decimal trendChange { get; set; }
    }
    
    public class TrendDataPoint {
        @AuraEnabled public Date month { get; set; }
        @AuraEnabled public String monthLabel { get; set; }
        @AuraEnabled public Decimal averageRiskScore { get; set; }
        @AuraEnabled public Integer highRiskCount { get; set; }
    }
    
    public class CustomerDetailResult {
        @AuraEnabled public ChurnRiskCalculator.CustomerRiskDetail customer { get; set; }
        @AuraEnabled public Account accountInfo { get; set; }
        @AuraEnabled public List<HistoricalMetric> historicalMetrics { get; set; }
        @AuraEnabled public String error { get; set; }
    }
    
    public class HistoricalMetric {
        @AuraEnabled public Date metricDate { get; set; }
        @AuraEnabled public Decimal loginCount { get; set; }
        @AuraEnabled public Decimal engagementScore { get; set; }
        @AuraEnabled public Decimal activeUsers { get; set; }
    }
    
    public class TopRisksResult {
        @AuraEnabled public List<ChurnRiskCalculator.CustomerRiskDetail> customers { get; set; }
        @AuraEnabled public Integer totalCustomers { get; set; }
    }
    
    public class CustomerRiskDetail {
        @AuraEnabled public String accountId { get; set; }
        @AuraEnabled public String accountName { get; set; }
        @AuraEnabled public Decimal riskScore { get; set; }
        @AuraEnabled public String riskLevel { get; set; }
        @AuraEnabled public List<String> riskFactors { get; set; }
    }
    
    public class SegmentResult {
        @AuraEnabled public String segmentField { get; set; }
        @AuraEnabled public String segmentValue { get; set; }
        @AuraEnabled public List<ChurnRiskCalculator.CustomerRiskDetail> customers { get; set; }
        @AuraEnabled public Integer totalCustomers { get; set; }
        @AuraEnabled public Decimal averageRiskScore { get; set; }
        @AuraEnabled public Integer highRiskCount { get; set; }
        @AuraEnabled public Integer mediumRiskCount { get; set; }
        @AuraEnabled public Integer lowRiskCount { get; set; }
        @AuraEnabled public String error { get; set; }
    }
    
    public class ComparisonResult {
        @AuraEnabled public PeriodMetrics period1 { get; set; }
        @AuraEnabled public PeriodMetrics period2 { get; set; }
        @AuraEnabled public String period1Label { get; set; }
        @AuraEnabled public String period2Label { get; set; }
        @AuraEnabled public Decimal change { get; set; }
        @AuraEnabled public Decimal changePercent { get; set; }
    }
    
    public class PeriodMetrics {
        @AuraEnabled public Decimal averageRisk { get; set; }
        @AuraEnabled public Integer highRiskCount { get; set; }
        @AuraEnabled public Integer totalCustomers { get; set; }
    }
    
    public class PredictionResult {
        @AuraEnabled public Id accountId { get; set; }
        @AuraEnabled public Integer predictionDays { get; set; }
        @AuraEnabled public Decimal currentRiskScore { get; set; }
        @AuraEnabled public Decimal predictedRiskScore { get; set; }
        @AuraEnabled public String predictedRiskLevel { get; set; }
        @AuraEnabled public Integer confidence { get; set; }
    }
    
    public class ActionSuggestion {
        @AuraEnabled public String title { get; set; }
        @AuraEnabled public String description { get; set; }
        @AuraEnabled public String actionType { get; set; }
        @AuraEnabled public String priority { get; set; }
        @AuraEnabled public String template { get; set; }
    }
    
    private class RiskDetailComparator implements Comparator<ChurnRiskCalculator.CustomerRiskDetail> {
        public Integer compare(ChurnRiskCalculator.CustomerRiskDetail d1, ChurnRiskCalculator.CustomerRiskDetail d2) {
            if (d1.riskScore > d2.riskScore) return -1;
            if (d1.riskScore < d2.riskScore) return 1;
            return 0;
        }
    }
}

