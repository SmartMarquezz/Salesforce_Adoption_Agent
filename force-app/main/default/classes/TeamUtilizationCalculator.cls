/**
 * Team Utilization Calculator
 * Calculates Salesforce utilization and ROI based on team member (User) activity
 * Tracks login activity, engagement, and identifies training needs
 * OPTIMIZED: Bulkified to avoid SOQL query limits
 */
public with sharing class TeamUtilizationCalculator {
    
    public class UtilizationResult {
        @AuraEnabled public Decimal overallUtilizationScore { get; set; }
        @AuraEnabled public String overallUtilizationLevel { get; set; }
        @AuraEnabled public Integer totalUsers { get; set; }
        @AuraEnabled public Integer highRiskCount { get; set; }
        @AuraEnabled public Integer mediumRiskCount { get; set; }
        @AuraEnabled public Integer lowRiskCount { get; set; }
        @AuraEnabled public Decimal averageROI { get; set; }
        @AuraEnabled public List<UserUtilizationDetail> userDetails { get; set; }
    }
    
    public class UserUtilizationDetail {
        @AuraEnabled public String userId { get; set; }
        @AuraEnabled public String userName { get; set; }
        @AuraEnabled public String userEmail { get; set; }
        @AuraEnabled public Decimal utilizationScore { get; set; }
        @AuraEnabled public String utilizationLevel { get; set; }
        @AuraEnabled public List<String> riskFactors { get; set; }
        @AuraEnabled public Decimal roiScore { get; set; }
        @AuraEnabled public Boolean needsTraining { get; set; }
        @AuraEnabled public Decimal engagementScore { get; set; }
        @AuraEnabled public Decimal featureUsageScore { get; set; }
    }
    
    /**
     * Calculate overall team utilization across all active users (BULKIFIED)
     */
    public static UtilizationResult calculateOverallUtilization(Integer limitCount) {
        UtilizationResult result = new UtilizationResult();
        
        // Analyze ALL users by default (up to 2000 to avoid limits)
        Integer maxUsers = limitCount != null ? limitCount : 2000;
        
        // Get all active users - 1 query
        List<User> users = [
            SELECT Id, Name, Email, IsActive, Profile.Name
            FROM User
            WHERE IsActive = true
            AND Profile.Name != null
            ORDER BY Name
            LIMIT :maxUsers
        ];
        
        if (users.isEmpty()) {
            result.totalUsers = 0;
            result.overallUtilizationScore = 0;
            result.overallUtilizationLevel = 'Low';
            result.highRiskCount = 0;
            result.mediumRiskCount = 0;
            result.lowRiskCount = 0;
            result.averageROI = 0;
            result.userDetails = new List<UserUtilizationDetail>();
            return result;
        }
        
        Set<Id> userIds = new Set<Id>();
        for (User u : users) {
            userIds.add(u.Id);
        }
        
        // Bulk fetch all metrics - 1 query total
        Map<Id, List<TeamUtilizationMetric__c>> metricsByUser = getMetricsByUser(userIds);
        
        // Process all users in memory (no more queries)
        List<UserUtilizationDetail> userDetails = new List<UserUtilizationDetail>();
        Integer totalUtilizationScore = 0;
        Decimal totalROI = 0;
        Integer highRisk = 0;
        Integer mediumRisk = 0;
        Integer lowRisk = 0;
        
        for (User u : users) {
            UserUtilizationDetail detail = calculateUserUtilizationBulk(
                u, 
                metricsByUser.get(u.Id)
            );
            userDetails.add(detail);
            
            totalUtilizationScore += Integer.valueOf(detail.utilizationScore);
            totalROI += detail.roiScore;
            
            if (detail.utilizationLevel == 'High Risk') {
                highRisk++;
            } else if (detail.utilizationLevel == 'Medium Risk') {
                mediumRisk++;
            } else {
                lowRisk++;
            }
        }
        
        // Calculate overall scores
        result.overallUtilizationScore = (Decimal.valueOf(totalUtilizationScore) / users.size()).setScale(0);
        // Get risk level based on utilization (inverse: low utilization = high risk)
        Decimal avgRiskScore = 100 - result.overallUtilizationScore;
        result.overallUtilizationLevel = getUtilizationLevel(avgRiskScore);
        result.highRiskCount = highRisk;
        result.mediumRiskCount = mediumRisk;
        result.lowRiskCount = lowRisk;
        result.averageROI = (totalROI / users.size()).setScale(2);
        result.totalUsers = users.size();
        
        // Sort by utilization score descending (lowest first - users needing attention)
        userDetails.sort(new UtilizationDetailComparator());
        // Return ALL users, not just top 10
        result.userDetails = userDetails;
        
        return result;
    }
    
    /**
     * Calculate utilization for a specific user
     */
    public static UserUtilizationDetail calculateUserUtilization(Id userId) {
        User u = [SELECT Id, Name, Email, IsActive, Profile.Name FROM User WHERE Id = :userId LIMIT 1];
        
        Set<Id> userIds = new Set<Id>{userId};
        Map<Id, List<TeamUtilizationMetric__c>> metricsByUser = getMetricsByUser(userIds);
        
        return calculateUserUtilizationBulk(u, metricsByUser.get(userId));
    }
    
    /**
     * Bulkified version - calculates utilization using pre-fetched data
     */
    private static UserUtilizationDetail calculateUserUtilizationBulk(
        User u, 
        List<TeamUtilizationMetric__c> metrics
    ) {
        UserUtilizationDetail detail = new UserUtilizationDetail();
        detail.userId = u.Id;
        detail.userName = u.Name;
        detail.userEmail = u.Email;
        detail.riskFactors = new List<String>();
        detail.needsTraining = false;
        
        Decimal utilizationScore = 0;
        
        // Factor 1: Login activity drop (measures Salesforce utilization)
        Decimal loginDropRisk = calculateLoginDropRiskBulk(metrics);
        utilizationScore += loginDropRisk;
        if (loginDropRisk >= 40) {
            detail.riskFactors.add('Significant drop in login activity (>20% month-over-month) - Salesforce underutilization');
            detail.needsTraining = true;
        }
        
        // Factor 2: Low engagement score
        Decimal engagementRisk = calculateEngagementRiskBulk(metrics);
        utilizationScore += engagementRisk;
        if (engagementRisk >= 30) {
            detail.riskFactors.add('Low engagement score (<50) - may need training');
            detail.needsTraining = true;
        }
        
        // Factor 3: Low feature usage
        Decimal featureRisk = calculateFeatureUsageRiskBulk(metrics);
        utilizationScore += featureRisk;
        if (featureRisk >= 20) {
            detail.riskFactors.add('Low feature usage - missing out on Salesforce capabilities');
            detail.needsTraining = true;
        }
        
        // The utilizationScore is actually a RISK score (0-100)
        // Invert it to show actual UTILIZATION (100 - risk)
        // Higher risk = Lower utilization
        Decimal riskScore = utilizationScore > 100 ? 100 : utilizationScore;
        Decimal actualUtilization = 100 - riskScore;
        
        // Calculate ROI Score (based on utilization)
        // Higher utilization = better ROI
        detail.roiScore = calculateROIScore(riskScore);
        
        // Store actual utilization percentage (not risk)
        detail.utilizationScore = actualUtilization < 0 ? 0 : actualUtilization.setScale(0);
        detail.utilizationLevel = getUtilizationLevel(riskScore);
        
        // Extract engagement and feature usage scores from most recent metric
        if (metrics != null && !metrics.isEmpty()) {
            List<TeamUtilizationMetric__c> sortedMetrics = new List<TeamUtilizationMetric__c>(metrics);
            sortedMetrics.sort(new MetricDateComparator());
            TeamUtilizationMetric__c mostRecent = sortedMetrics[0];
            // Round to 1 decimal place for clean display
            detail.engagementScore = mostRecent.Engagement_Score__c != null ? mostRecent.Engagement_Score__c.setScale(1) : 0;
            detail.featureUsageScore = mostRecent.Feature_Usage_Score__c != null ? mostRecent.Feature_Usage_Score__c.setScale(1) : 0;
        } else {
            detail.engagementScore = 0;
            detail.featureUsageScore = 0;
        }
        
        return detail;
    }
    
    /**
     * Bulk fetch metrics for all users - 1 query total
     */
    private static Map<Id, List<TeamUtilizationMetric__c>> getMetricsByUser(Set<Id> userIds) {
        Map<Id, List<TeamUtilizationMetric__c>> metricsMap = new Map<Id, List<TeamUtilizationMetric__c>>();
        
        // Initialize map
        for (Id userId : userIds) {
            metricsMap.put(userId, new List<TeamUtilizationMetric__c>());
        }
        
        // Fetch all metrics for all users in one query
        List<TeamUtilizationMetric__c> allMetrics = [
            SELECT User__c, Login_Count__c, Metric_Date__c, Engagement_Score__c, 
                   Feature_Usage_Score__c, Active_Days__c
            FROM TeamUtilizationMetric__c
            WHERE User__c IN :userIds
            ORDER BY User__c, Metric_Date__c DESC
        ];
        
        // Group by user
        for (TeamUtilizationMetric__c metric : allMetrics) {
            if (metricsMap.containsKey(metric.User__c)) {
                metricsMap.get(metric.User__c).add(metric);
            }
        }
        
        return metricsMap;
    }
    
    /**
     * Calculate risk based on login activity drop
     * Login_Count__c represents user login activity to Salesforce.
     * A drop indicates declining Salesforce utilization.
     */
    private static Decimal calculateLoginDropRiskBulk(List<TeamUtilizationMetric__c> metrics) {
        if (metrics == null || metrics.size() < 2) {
            return 0;
        }
        
        // Sort by date descending (most recent first)
        List<TeamUtilizationMetric__c> sortedMetrics = new List<TeamUtilizationMetric__c>(metrics);
        sortedMetrics.sort(new MetricDateComparator());
        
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
     * Calculate risk based on engagement score
     */
    private static Decimal calculateEngagementRiskBulk(List<TeamUtilizationMetric__c> metrics) {
        if (metrics == null || metrics.isEmpty()) {
            return 30; // No data = risk
        }
        
        // Sort by date descending and get most recent
        List<TeamUtilizationMetric__c> sortedMetrics = new List<TeamUtilizationMetric__c>(metrics);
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
     * Calculate risk based on feature usage
     */
    private static Decimal calculateFeatureUsageRiskBulk(List<TeamUtilizationMetric__c> metrics) {
        if (metrics == null || metrics.isEmpty()) {
            return 20; // No data = risk
        }
        
        // Sort by date descending and get most recent
        List<TeamUtilizationMetric__c> sortedMetrics = new List<TeamUtilizationMetric__c>(metrics);
        sortedMetrics.sort(new MetricDateComparator());
        
        Decimal featureScore = sortedMetrics[0].Feature_Usage_Score__c != null ? sortedMetrics[0].Feature_Usage_Score__c : 0;
        
        if (featureScore == 0) {
            return 20; // No data = risk
        }
        
        // <30 = 20 points, 30-50 = 10 points
        if (featureScore < 30) {
            return 20;
        } else if (featureScore < 50) {
            return 10;
        }
        
        return 0;
    }
    
    /**
     * Calculate ROI score based on utilization
     * Higher utilization = better ROI (more value from Salesforce investment)
     */
    private static Decimal calculateROIScore(Decimal utilizationScore) {
        // ROI is inverse of risk: Low risk (high utilization) = High ROI
        // Scale: 0-100 risk becomes 100-0 ROI
        Decimal roi = 100 - utilizationScore;
        return roi < 0 ? 0 : roi;
    }
    
    /**
     * Get utilization level based on score
     */
    private static String getUtilizationLevel(Decimal score) {
        if (score >= 70) {
            return 'High Risk';
        } else if (score >= 40) {
            return 'Medium Risk';
        } else {
            return 'Low Risk';
        }
    }
    
    /**
     * Comparator for sorting utilization details by score
     */
    private class UtilizationDetailComparator implements Comparator<UserUtilizationDetail> {
        public Integer compare(UserUtilizationDetail d1, UserUtilizationDetail d2) {
            if (d1.utilizationScore > d2.utilizationScore) {
                return -1;
            } else if (d1.utilizationScore < d2.utilizationScore) {
                return 1;
            }
            return 0;
        }
    }
    
    /**
     * Comparator for sorting metrics by date
     */
    private class MetricDateComparator implements Comparator<TeamUtilizationMetric__c> {
        public Integer compare(TeamUtilizationMetric__c m1, TeamUtilizationMetric__c m2) {
            if (m1.Metric_Date__c > m2.Metric_Date__c) {
                return -1; // More recent first
            } else if (m1.Metric_Date__c < m2.Metric_Date__c) {
                return 1;
            }
            return 0;
        }
    }
}

