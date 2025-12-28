/**
 * Test class for CustomerSuccessAgentController
 */
@isTest
private class CustomerSuccessAgentControllerTest {
    
    @testSetup
    static void setupTestData() {
        // Create test account
        Account acc = new Account(Name = 'Test Account', Customer_Tier__c = 'Enterprise');
        insert acc;
        
        // Create metrics
        CustomerSuccessMetric__c metric = new CustomerSuccessMetric__c(
            Account__c = acc.Id,
            Metric_Date__c = Date.today().toStartOfMonth(),
            Login_Count__c = 500,
            Engagement_Score__c = 60,
            Active_Users__c = 20
        );
        insert metric;
    }
    
    @isTest
    static void testProcessQueryChurnRisk() {
        Test.startTest();
        CustomerSuccessAgentController.AgentResponse response = 
            CustomerSuccessAgentController.processQuery('What is the churn risk?', null);
        Test.stopTest();
        
        System.assertNotEquals(null, response, 'Response should not be null');
        System.assertEquals('churnRisk', response.type, 'Should return churn risk type');
        System.assertNotEquals(null, response.message, 'Message should not be null');
        System.assertNotEquals(null, response.data, 'Data should not be null');
    }
    
    @isTest
    static void testProcessQueryGeneric() {
        Test.startTest();
        CustomerSuccessAgentController.AgentResponse response = 
            CustomerSuccessAgentController.processQuery('Hello', null);
        Test.stopTest();
        
        System.assertNotEquals(null, response, 'Response should not be null');
        System.assertEquals('text', response.type, 'Should return text type');
        System.assertNotEquals(null, response.message, 'Message should not be null');
    }
    
    @isTest
    static void testGenerateTestData() {
        Test.startTest();
        String result = CustomerSuccessAgentController.generateTestData();
        Test.stopTest();
        
        System.assert(result.contains('successfully'), 'Should indicate success');
        
        // Verify data was created
        List<Account> accounts = [SELECT Id FROM Account];
        System.assert(accounts.size() > 1, 'Should have created multiple accounts');
    }
}

