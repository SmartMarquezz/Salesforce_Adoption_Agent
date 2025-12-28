# Troubleshooting Test Data Generation

## Common Issues and Solutions

### Issue 1: "No active users found"
**Error Message:** `No active users found. Please ensure you have active users in your org.`

**Solution:**
1. Go to **Setup** → **Users** → **Users**
2. Verify you have at least one active user
3. If no active users, create a test user or activate an existing user

### Issue 2: "SObject type 'TeamUtilizationMetric__c' is not supported"
**Error Message:** `SObject type 'TeamUtilizationMetric__c' is not supported`

**Solution:**
The custom object hasn't been deployed. Deploy it:
```bash
sf project deploy start --source-dir force-app/main/default/objects/TeamUtilizationMetric__c --target-org YourOrgAlias
```

Or deploy everything:
```bash
sf project deploy start --source-dir force-app --target-org YourOrgAlias
```

### Issue 3: "Insufficient access rights"
**Error Message:** `Insufficient access rights on object TeamUtilizationMetric__c`

**Solution:**
1. Go to **Setup** → **Object Manager** → **Team Utilization Metric**
2. Click **Sharing Settings**
3. Ensure your profile has Read/Write access
4. Or go to **Setup** → **Profiles** → Your Profile → **Object Settings** → **Team Utilization Metric** → Set to **Read/Write**

### Issue 4: Wrong Method Called
**Problem:** Calling `CustomerSuccessDataGenerator.generateTestData()` instead of `TeamUtilizationDataGenerator.generateTestData()`

**Solution:**
Use the correct method:
```apex
TeamUtilizationDataGenerator.generateTestData();
```

## Step-by-Step Diagnostic

### Step 1: Check if Object Exists
1. Go to **Setup** → **Object Manager**
2. Search for "Team Utilization Metric"
3. If it doesn't exist, deploy it (see Issue 2)

### Step 2: Check Active Users
1. Go to **Setup** → **Users** → **Users**
2. Filter by "Active Users"
3. Verify you have at least 1 active user
4. If not, create or activate a user

### Step 3: Check Permissions
1. Go to **Setup** → **Profiles** → Your Profile
2. Click **Object Settings**
3. Find "Team Utilization Metric"
4. Ensure permissions are set to **Read/Write**

### Step 4: Try Generating Data
**Option A: Developer Console**
1. Press **Ctrl+E** (Windows) or **Cmd+E** (Mac)
2. **Debug** → **Open Execute Anonymous Window**
3. Paste:
```apex
try {
    TeamUtilizationDataGenerator.generateTestData();
    System.debug('SUCCESS: Test data generated');
} catch (Exception e) {
    System.debug('ERROR: ' + e.getMessage());
    System.debug('STACK: ' + e.getStackTraceString());
}
```
4. Check "Open Log"
5. Click **Execute**
6. Review the debug log for errors

**Option B: Via Chat Agent**
1. Open the Customer Success Agent
2. Ask: "Generate test data"
3. Check the response for errors

## Quick Fix Script

Run this in Developer Console to diagnose all issues:

```apex
// Diagnostic Script
System.debug('=== DIAGNOSTIC START ===');

// Check 1: Active Users
List<User> users = [SELECT Id, Name, Email, IsActive FROM User WHERE IsActive = true LIMIT 5];
System.debug('Active Users Found: ' + users.size());
if (users.isEmpty()) {
    System.debug('ERROR: No active users found!');
} else {
    System.debug('Users: ' + users);
}

// Check 2: Object Exists
try {
    Schema.SObjectType objType = Schema.getGlobalDescribe().get('TeamUtilizationMetric__c');
    if (objType == null) {
        System.debug('ERROR: TeamUtilizationMetric__c object does not exist!');
    } else {
        System.debug('SUCCESS: TeamUtilizationMetric__c object exists');
        
        // Check 3: Permissions
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        System.debug('Is Createable: ' + objDescribe.isCreateable());
        System.debug('Is Updateable: ' + objDescribe.isUpdateable());
        System.debug('Is Accessible: ' + objDescribe.isAccessible());
        
        if (!objDescribe.isCreateable()) {
            System.debug('ERROR: No permission to create TeamUtilizationMetric__c records!');
        }
    }
} catch (Exception e) {
    System.debug('ERROR: ' + e.getMessage());
}

// Check 4: Try to Generate
try {
    TeamUtilizationDataGenerator.generateTestData();
    System.debug('SUCCESS: Test data generated successfully!');
} catch (Exception e) {
    System.debug('ERROR Generating Data: ' + e.getMessage());
    System.debug('STACK TRACE: ' + e.getStackTraceString());
}

System.debug('=== DIAGNOSTIC END ===');
```

## Expected Output After Success

After successful generation, you should see:
- Debug log: `Generated test data for X users: Y metric records`
- In Salesforce: Go to **Team Utilization Metrics** tab to see the records
- Each active user should have 6 months of metrics (one per month)

## Still Not Working?

1. **Check the Debug Log** - Look for specific error messages
2. **Verify Deployment** - Make sure all components are deployed
3. **Check Profile Permissions** - Ensure your profile can create custom objects
4. **Try Manual Creation** - Try creating a TeamUtilizationMetric__c record manually to test permissions

