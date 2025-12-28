# Generate Low Login Activity Test Data

This guide shows you how to create realistic test data with accounts that have low sales team login activity to test the Salesforce utilization risk detection.

## ✅ Code is Already Deployed

Based on `FINAL_DEPLOYMENT_STATUS.md`, your code is deployed to:
- **Org:** hedgeserv2.my.salesforce.com
- **Status:** ✅ All components deployed

## How to Generate Low Login Activity Test Data

### Option 1: Via Chat Agent (Easiest)

1. **Open the chat agent** in your Salesforce org
   - Click the bot icon (if added to Utility Bar)
   - Or navigate to a page where the component is added

2. **Ask the agent:**
   ```
   Generate low login activity test data
   ```
   or
   ```
   Create test data with low activity
   ```

3. The agent will create 10 accounts with different patterns of low login activity

### Option 2: Via Developer Console

1. **Open Developer Console** in Salesforce
   - Setup → Developer Console
   - Or click the gear icon → Developer Console

2. **Execute Anonymous Apex:**
   ```apex
   CustomerSuccessDataGenerator.generateLowLoginActivityTestData();
   ```

3. Click **Execute** (or press Ctrl+E / Cmd+E)

### Option 3: Via Anonymous Apex in Setup

1. **Setup** → **Apex** → **Execute Anonymous**
2. Paste the code:
   ```apex
   CustomerSuccessDataGenerator.generateLowLoginActivityTestData();
   ```
3. Click **Execute**

## What Gets Created

The method creates **10 accounts** with realistic low login activity patterns:

### Pattern 1: Very Low from Start (3 accounts)
- **Account names:** "Low Activity [Company Name]"
- **Login activity:** Starts at ~150 logins/month, drops to ~30
- **Engagement:** Starts at 40, drops to 10
- **Risk level:** High (consistently low utilization)

### Pattern 2: Moderate Start, Sharp Decline (3 accounts)
- **Login activity:** Was 400 logins/month, drops to ~70 in last 3 months
- **Engagement:** Was 60, drops to 21
- **Risk level:** High (recent underutilization detected)

### Pattern 3: Recent Sharp Drop (4 accounts)
- **Login activity:** Was 600 logins/month, drops to ~80 in last 4 months
- **Engagement:** Was 75, drops to 13
- **Risk level:** High (was good, now showing underutilization)

## Test the Agent

After generating the data, test the agent with these queries:

1. **Overall risk:**
   ```
   What is the churn risk I have right now within all my customers?
   ```

2. **Top risks:**
   ```
   Show me top 5 high risk customers
   ```

3. **Specific account:**
   ```
   What's the risk for Low Activity TechNova Systems?
   ```

4. **Trends:**
   ```
   Show churn trend over 6 months
   ```

## Expected Results

You should see:
- ✅ **High risk scores** (70-100) for accounts with low login activity
- ✅ **Risk factors** mentioning "Significant drop in sales team login activity"
- ✅ **Action suggestions** recommending "Salesforce Utilization Recovery" and training
- ✅ **Dashboard visualization** showing the risk distribution

## Understanding the Metrics

- **Login_Count__c** = Sales team login activity (how many times your sales team logged into Salesforce)
- **Drop >20%** = High risk indicator (significant underutilization)
- **Drop 10-20%** = Medium risk (declining utilization)
- **Drop 0-10%** = Low risk (slight decline)

## Clean Up (Optional)

If you want to delete the test data:

```apex
// Delete test accounts (this will cascade delete related records)
List<Account> testAccounts = [SELECT Id FROM Account WHERE Name LIKE 'Low Activity%'];
delete testAccounts;
```

## Next Steps

1. Generate the low login activity test data
2. Test the agent queries
3. Review the risk scores and recommendations
4. Verify the dashboard shows the high-risk accounts

---

**Note:** The data generator creates 6 months of historical metrics for each account, showing the decline pattern over time. This makes the risk detection more realistic and testable.

