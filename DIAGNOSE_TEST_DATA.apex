// Diagnostic Script for Test Data Generation
// Run this in Developer Console: Debug → Execute Anonymous Window

System.debug('=== TEST DATA GENERATION DIAGNOSTIC ===');
System.debug('');

// Check 1: Active Users
System.debug('CHECK 1: Active Users');
List<User> users = [SELECT Id, Name, Email, IsActive, Profile.Name FROM User WHERE IsActive = true LIMIT 10];
System.debug('Active Users Found: ' + users.size());
if (users.isEmpty()) {
    System.debug('❌ ERROR: No active users found!');
    System.debug('SOLUTION: Go to Setup → Users → Users and activate at least one user.');
} else {
    System.debug('✅ SUCCESS: Found ' + users.size() + ' active user(s)');
    for (User u : users) {
        System.debug('  - ' + u.Name + ' (' + u.Email + ') - Profile: ' + u.Profile.Name);
    }
}
System.debug('');

// Check 2: TeamUtilizationMetric__c Object Exists
System.debug('CHECK 2: TeamUtilizationMetric__c Object');
try {
    Schema.SObjectType objType = Schema.getGlobalDescribe().get('TeamUtilizationMetric__c');
    if (objType == null) {
        System.debug('❌ ERROR: TeamUtilizationMetric__c object does not exist!');
        System.debug('SOLUTION: Deploy the object: sf project deploy start --source-dir force-app/main/default/objects/TeamUtilizationMetric__c');
    } else {
        System.debug('✅ SUCCESS: TeamUtilizationMetric__c object exists');
        
        // Check 3: Permissions
        System.debug('');
        System.debug('CHECK 3: Permissions');
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        System.debug('Is Accessible: ' + objDescribe.isAccessible());
        System.debug('Is Createable: ' + objDescribe.isCreateable());
        System.debug('Is Updateable: ' + objDescribe.isUpdateable());
        System.debug('Is Deletable: ' + objDescribe.isDeletable());
        
        if (!objDescribe.isAccessible()) {
            System.debug('❌ ERROR: No access to TeamUtilizationMetric__c object!');
            System.debug('SOLUTION: Setup → Profiles → Your Profile → Object Settings → Team Utilization Metric → Set to Read');
        } else if (!objDescribe.isCreateable()) {
            System.debug('❌ ERROR: No permission to create TeamUtilizationMetric__c records!');
            System.debug('SOLUTION: Setup → Profiles → Your Profile → Object Settings → Team Utilization Metric → Set to Read/Write');
        } else {
            System.debug('✅ SUCCESS: All permissions are correct');
        }
    }
} catch (Exception e) {
    System.debug('❌ ERROR: ' + e.getMessage());
    System.debug('STACK: ' + e.getStackTraceString());
}
System.debug('');

// Check 4: Try to Generate Test Data
System.debug('CHECK 4: Generate Test Data');
try {
    TeamUtilizationDataGenerator.generateTestData();
    System.debug('✅ SUCCESS: Test data generated successfully!');
    System.debug('');
    System.debug('Verify: Go to Team Utilization Metrics tab to see the generated records.');
} catch (Exception e) {
    System.debug('❌ ERROR: Failed to generate test data');
    System.debug('Error Message: ' + e.getMessage());
    System.debug('Error Type: ' + e.getTypeName());
    System.debug('Stack Trace: ' + e.getStackTraceString());
    System.debug('');
    System.debug('TROUBLESHOOTING:');
    if (e.getMessage().contains('SObject type') && e.getMessage().contains('is not supported')) {
        System.debug('  → The TeamUtilizationMetric__c object is not deployed');
        System.debug('  → Deploy: sf project deploy start --source-dir force-app --target-org YourOrg');
    } else if (e.getMessage().contains('No active users')) {
        System.debug('  → No active users found in your org');
        System.debug('  → Activate users: Setup → Users → Users');
    } else if (e.getMessage().contains('Insufficient access')) {
        System.debug('  → Permission issue');
        System.debug('  → Check: Setup → Profiles → Your Profile → Object Settings');
    } else {
        System.debug('  → See TROUBLESHOOT_TEST_DATA.md for detailed help');
    }
}

System.debug('');
System.debug('=== DIAGNOSTIC COMPLETE ===');

