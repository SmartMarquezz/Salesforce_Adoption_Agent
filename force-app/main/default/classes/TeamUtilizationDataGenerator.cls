/**
 * Team Utilization Data Generator
 * Creates realistic test data for team member (User) activity tracking
 * Generates login activity, engagement, and feature usage metrics
 */
public with sharing class TeamUtilizationDataGenerator {
    
    public static void generateTestData() {
        // Get active users (up to 10 for testing)
        List<User> users = [
            SELECT Id, Name, Email, IsActive, Profile.Name
            FROM User
            WHERE IsActive = true
            AND Profile.Name != null
            ORDER BY Name
            LIMIT 10
        ];
        
        if (users.isEmpty()) {
            throw new CalloutException('No active users found. Please ensure you have active users in your org.');
        }
        
        // Delete existing metrics for these users to avoid duplicates
        Set<Id> userIds = new Set<Id>();
        for (User u : users) {
            userIds.add(u.Id);
        }
        List<TeamUtilizationMetric__c> existingMetrics = [
            SELECT Id FROM TeamUtilizationMetric__c WHERE User__c IN :userIds
        ];
        if (!existingMetrics.isEmpty()) {
            delete existingMetrics;
        }
        
        // Create metrics for users
        List<TeamUtilizationMetric__c> metrics = createUserMetrics(users);
        insert metrics;
        
        // Return count for confirmation
        System.debug('Generated test data for ' + users.size() + ' users: ' + metrics.size() + ' metric records');
    }
    
    /**
     * Generate test data with low login activity for testing
     */
    public static void generateLowActivityTestData() {
        // Get active users (up to 10 for testing)
        List<User> users = [
            SELECT Id, Name, Email, IsActive, Profile.Name
            FROM User
            WHERE IsActive = true
            AND Profile.Name != null
            LIMIT 10
        ];
        
        if (users.isEmpty()) {
            throw new CalloutException('No active users found. Please ensure you have active users in your org.');
        }
        
        // Create metrics with low activity patterns
        List<TeamUtilizationMetric__c> metrics = createLowActivityMetrics(users);
        insert metrics;
    }
    
    private static List<TeamUtilizationMetric__c> createUserMetrics(List<User> users) {
        List<TeamUtilizationMetric__c> metrics = new List<TeamUtilizationMetric__c>();
        
        for (Integer userIndex = 0; userIndex < users.size(); userIndex++) {
            User u = users[userIndex];
            
            // Create metrics for last 6 months
            for (Integer month = 0; month < 6; month++) {
                // Determine risk profile based on user index
                Boolean isHighRisk = (userIndex < Math.floor(users.size() * 0.3)); // First 30% = high risk
                Boolean isMediumRisk = (userIndex >= Math.floor(users.size() * 0.3) && 
                                       userIndex < Math.floor(users.size() * 0.6)); // Next 30% = medium risk
                
                Decimal baseLoginCount = 500;
                Decimal baseEngagement = 70;
                Decimal baseFeatureUsage = 60;
                
                if (isHighRisk) {
                    // High risk: declining logins over time
                    baseLoginCount = 600 - (month * 70); // Drops from 600 to 180
                    baseEngagement = 70 - (month * 8); // Drops from 70 to 22
                    baseFeatureUsage = 60 - (month * 7); // Drops from 60 to 18
                } else if (isMediumRisk) {
                    // Medium risk: slight decline
                    baseLoginCount = 500 - (month * 25); // Drops from 500 to 375
                    baseEngagement = 70 - (month * 3); // Drops from 70 to 55
                    baseFeatureUsage = 60 - (month * 2); // Drops from 60 to 50
                } else {
                    // Low risk: stable or slight increase
                    baseLoginCount = 450 + (month * 10); // Increases from 450 to 500
                    baseEngagement = 70 + (month * 2); // Increases from 70 to 80
                    baseFeatureUsage = 60 + (month * 3); // Increases from 60 to 75
                }
                
                // Add some variance
                Decimal loginCount = baseLoginCount + (Math.random() * 40) - 20;
                Decimal engagement = baseEngagement + (Math.random() * 8) - 4;
                Decimal featureUsage = baseFeatureUsage + (Math.random() * 6) - 3;
                Decimal activeDays = Math.floor(Math.random() * 5) + 15; // 15-20 active days
                
                TeamUtilizationMetric__c metric = new TeamUtilizationMetric__c(
                    User__c = u.Id,
                    Metric_Date__c = Date.today().addMonths(-month).toStartOfMonth(),
                    Login_Count__c = Math.max(0, loginCount),
                    Active_Days__c = activeDays,
                    Feature_Usage_Score__c = Math.max(0, Math.min(100, featureUsage)),
                    Engagement_Score__c = Math.max(0, Math.min(100, engagement))
                );
                metrics.add(metric);
            }
        }
        
        return metrics;
    }
    
    private static List<TeamUtilizationMetric__c> createLowActivityMetrics(List<User> users) {
        List<TeamUtilizationMetric__c> metrics = new List<TeamUtilizationMetric__c>();
        
        for (Integer userIndex = 0; userIndex < users.size(); userIndex++) {
            User u = users[userIndex];
            
            // Create 6 months of data showing declining login activity
            for (Integer month = 0; month < 6; month++) {
                Decimal baseLoginCount;
                Decimal baseEngagement;
                Decimal baseFeatureUsage;
                
                if (userIndex < 6) {
                    // Very low activity from the start, declining further
                    baseLoginCount = 100 - (month * 15); // Drops from 100 to 10
                    baseEngagement = 35 - (month * 4); // Drops from 35 to 11
                    baseFeatureUsage = 25 - (month * 3); // Drops from 25 to 7
                } else if (userIndex < 12) {
                    // Moderate start, sharp recent decline
                    if (month < 3) {
                        baseLoginCount = 350 - (month * 20); // Was 350, 330, 310
                        baseEngagement = 55 - (month * 2);
                        baseFeatureUsage = 45 - (month * 2);
                    } else {
                        // Sharp drop in last 3 months
                        baseLoginCount = 250 - ((month - 3) * 50); // Drops to 50
                        baseEngagement = 49 - ((month - 3) * 8); // Drops to 25
                        baseFeatureUsage = 39 - ((month - 3) * 6); // Drops to 21
                    }
                } else {
                    // Recent sharp drop (was good, now bad)
                    if (month < 2) {
                        baseLoginCount = 500 - (month * 15); // Was 500, 485
                        baseEngagement = 75 - (month * 1);
                        baseFeatureUsage = 65 - (month * 1);
                    } else {
                        // Sharp drop in last 4 months
                        baseLoginCount = 470 - ((month - 2) * 100); // Drops to 70
                        baseEngagement = 74 - ((month - 2) * 12); // Drops to 26
                        baseFeatureUsage = 64 - ((month - 2) * 10); // Drops to 24
                    }
                }
                
                // Add some variance but keep it realistic
                Decimal loginCount = Math.max(5, baseLoginCount + (Math.random() * 20) - 10);
                Decimal engagement = Math.max(5, Math.min(100, baseEngagement + (Math.random() * 6) - 3));
                Decimal featureUsage = Math.max(5, Math.min(100, baseFeatureUsage + (Math.random() * 5) - 2));
                Decimal activeDays = Math.floor(Math.random() * 8) + 5; // 5-13 active days (low)
                
                TeamUtilizationMetric__c metric = new TeamUtilizationMetric__c(
                    User__c = u.Id,
                    Metric_Date__c = Date.today().addMonths(-month).toStartOfMonth(),
                    Login_Count__c = Math.max(0, loginCount),
                    Active_Days__c = activeDays,
                    Feature_Usage_Score__c = featureUsage,
                    Engagement_Score__c = engagement
                );
                metrics.add(metric);
            }
        }
        
        return metrics;
    }
}

