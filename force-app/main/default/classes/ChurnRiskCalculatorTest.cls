/**
 * Test class for ChurnRiskCalculator
 */
@isTest
private class ChurnRiskCalculatorTest {
    
    @testSetup
    static void setupTestData() {
        // Create test accounts
        List<Account> accounts = new List<Account>();
        for (Integer i = 1; i <= 5; i++) {
            accounts.add(new Account(
                Name = 'Test Customer ' + i,
                Customer_Tier__c = 'Enterprise'
            ));
        }
        insert accounts;
        
        // Create customer success metrics
        List<CustomerSuccessMetric__c> metrics = new List<CustomerSuccessMetric__c>();
        for (Account acc : accounts) {
            // High risk account - declining logins
            metrics.add(new CustomerSuccessMetric__c(
                Account__c = acc.Id,
                Metric_Date__c = Date.today().toStartOfMonth(),
                Login_Count__c = 300,
                Engagement_Score__c = 40,
                Active_Users__c = 10
            ));
            metrics.add(new CustomerSuccessMetric__c(
                Account__c = acc.Id,
                Metric_Date__c = Date.today().addMonths(-1).toStartOfMonth(),
                Login_Count__c = 400,
                Engagement_Score__c = 50,
                Active_Users__c = 15
            ));
        }
        insert metrics;
        
        // Create cases for some accounts
        List<Case> cases = new List<Case>();
        for (Integer i = 0; i < 3; i++) {
            cases.add(new Case(
                AccountId = accounts[i].Id,
                Subject = 'Test Case',
                Status = 'New',
                Priority = 'High'
            ));
            cases.add(new Case(
                AccountId = accounts[i].Id,
                Subject = 'Test Case 2',
                Status = 'New',
                Priority = 'Medium'
            ));
            cases.add(new Case(
                AccountId = accounts[i].Id,
                Subject = 'Test Case 3',
                Status = 'New',
                Priority = 'Low'
            ));
            cases.add(new Case(
                AccountId = accounts[i].Id,
                Subject = 'Test Case 4',
                Status = 'New',
                Priority = 'High'
            ));
        }
        insert cases;
    }
    
    @isTest
    static void testCalculateOverallChurnRisk() {
        Test.startTest();
        ChurnRiskCalculator.ChurnRiskResult result = ChurnRiskCalculator.calculateOverallChurnRisk(null);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(5, result.totalCustomers, 'Should have 5 customers');
        System.assert(result.overallRiskScore >= 0 && result.overallRiskScore <= 100, 'Risk score should be between 0-100');
        System.assertNotEquals(null, result.overallRiskLevel, 'Risk level should not be null');
    }
    
    @isTest
    static void testCalculateCustomerChurnRisk() {
        Account testAccount = [SELECT Id FROM Account LIMIT 1];
        
        Test.startTest();
        ChurnRiskCalculator.CustomerRiskDetail detail = ChurnRiskCalculator.calculateCustomerChurnRisk(testAccount.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, detail, 'Detail should not be null');
        System.assertEquals(testAccount.Id, detail.accountId, 'Account ID should match');
        System.assert(detail.riskScore >= 0 && detail.riskScore <= 100, 'Risk score should be between 0-100');
        System.assertNotEquals(null, detail.riskLevel, 'Risk level should not be null');
    }
    
    @isTest
    static void testCalculateOverallChurnRiskWithLimit() {
        Test.startTest();
        ChurnRiskCalculator.ChurnRiskResult result = ChurnRiskCalculator.calculateOverallChurnRisk(3);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.totalCustomers <= 3, 'Should respect limit');
    }
}

