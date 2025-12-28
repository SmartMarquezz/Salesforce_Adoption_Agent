# Deploy User-Based Tracking System

## What Changed

The system has been completely refactored to track **Salesforce Users (your internal team)** instead of Accounts (customers). This measures:
- **Team utilization** of Salesforce
- **ROI calculation** based on platform usage
- **Training needs** identification
- **Login activity tracking** per team member

## New Components Created

### 1. Custom Object: `TeamUtilizationMetric__c`
- Tracks user login activity, engagement, and feature usage
- Links to User (not Account)
- Fields: Login_Count__c, Active_Days__c, Engagement_Score__c, Feature_Usage_Score__c, ROI_Score__c

### 2. New Apex Classes
- **TeamUtilizationCalculator.cls** - Calculates utilization and ROI (bulkified, no SOQL issues)
- **TeamUtilizationDataGenerator.cls** - Generates test data for users

### 3. Updated Controller
- **CustomerSuccessAgentController.cls** - Now handles User-based queries

## Deployment Instructions

Since Salesforce CLI is not installed, deploy via **Salesforce UI**:

### Option 1: Deploy via Setup UI (Recommended)

1. **Go to your org:** https://hedgeserv2.lightning.force.com
2. **Setup** → **Custom Code** → **Apex Classes**
3. **Click "New"** and create each class:
   - Copy content from `TeamUtilizationCalculator.cls`
   - Copy content from `TeamUtilizationDataGenerator.cls`
   - Update `CustomerSuccessAgentController.cls` (click Edit on existing class)

4. **Setup** → **Object Manager** → **Create** → **Custom Object**
   - Create `TeamUtilizationMetric__c` using the metadata file as reference
   - Add all fields from the metadata file

### Option 2: Use VS Code with Salesforce Extension

If you have VS Code with Salesforce Extension:
1. Install Salesforce Extension Pack in VS Code
2. Authorize your org
3. Right-click on `force-app` folder → **Deploy Source to Org**

### Option 3: Install CLI and Deploy

```bash
# Install Salesforce CLI
npm install -g @salesforce/cli

# Authenticate
sf org login web --alias MyOrg

# Deploy
sf project deploy start --target-org MyOrg
```

## After Deployment

### 1. Generate Test Data

**Via Developer Console:**
```apex
TeamUtilizationDataGenerator.generateTestData();
```

**Or via Chat Agent:**
- Ask: "Generate test data"

### 2. Test the Agent

Ask the agent:
- "What is our team utilization?"
- "Show me users who need training"
- "What is our ROI with Salesforce?"

## Key Differences from Old System

| Old System | New System |
|------------|------------|
| Tracked Accounts (customers) | Tracks Users (your team) |
| CustomerSuccessMetric__c | TeamUtilizationMetric__c |
| ChurnRiskCalculator | TeamUtilizationCalculator |
| Risk of customer churn | Risk of platform underutilization |
| Customer engagement | Team engagement with Salesforce |

## Business Value

This new system helps you:
- ✅ **Measure ROI** - Is Salesforce worth the investment?
- ✅ **Identify training needs** - Who needs more training?
- ✅ **Track utilization** - Are we using Salesforce at full capacity?
- ✅ **Prevent license waste** - Are licenses being used effectively?

## Troubleshooting

**Error: "Too many SOQL queries"**
- ✅ Fixed! The new `TeamUtilizationCalculator` is fully bulkified
- Uses only 2 queries total (1 for Users, 1 for Metrics)

**No data showing:**
- Run `TeamUtilizationDataGenerator.generateTestData()` first
- Make sure you have active Users in your org

**Component not working:**
- Verify all classes are deployed
- Check that `TeamUtilizationMetric__c` object exists
- Regenerate test data

