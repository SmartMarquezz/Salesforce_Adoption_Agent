# Generate Realistic Test Data

The data generator has been updated to create realistic company names and meaningful churn scenarios.

## What Gets Created

- **25 Real Companies** with realistic names by industry:
  - Technology: Acme Software Solutions, TechNova Systems, CloudVantage Inc, etc.
  - Healthcare: MedCare Associates, HealthFirst Systems, PatientCare Solutions, etc.
  - Finance: Financial Partners Group, SecureBank Solutions, WealthManagement Pro, etc.
  - And more industries with realistic company names

- **Risk Distribution:**
  - **8 High-Risk Customers**: Declining logins, dropping engagement, multiple unresolved tickets
  - **9 Medium-Risk Customers**: Slight decline in metrics, some unresolved tickets
  - **8 Low-Risk Customers**: Stable or improving metrics, few issues

- **6 Months of Historical Metrics** per customer showing trends

- **Realistic Support Cases** with appropriate subjects

- **Opportunities** for engagement history

## How to Generate the Data

### Option 1: Developer Console (Easiest)

1. In Salesforce, press **Ctrl+E** (Windows) or **Cmd+E** (Mac) to open Developer Console
2. Click **Debug** → **Open Execute Anonymous Window**
3. Paste this code:
```apex
CustomerSuccessDataGenerator.generateTestData();
```
4. Check "Open Log" 
5. Click **Execute**
6. Wait for completion (you'll see "Script executed successfully")

### Option 2: VS Code / Terminal

If you have VS Code with Salesforce extensions:
1. Right-click on the file `CustomerSuccessDataGenerator.cls`
2. Select **SFDX: Execute Anonymous Apex**
3. Enter: `CustomerSuccessDataGenerator.generateTestData();`
4. Execute

### Option 3: Via the Chat Agent (After Setup)

Once you add the component to Utility Bar:
1. Open the Customer Success Agent
2. Ask: "Generate test data"
3. The agent will execute the generator

## What You'll See

After generating data, you'll have:

- **25 Accounts** with real company names
- **150 Customer Success Metrics** (6 months × 25 customers)
- **~75-100 Support Cases** with realistic distribution
- **~50-100 Opportunities** for engagement history

## Test the Agent

After data is generated, try these queries:

1. **"What is the churn risk I have right now within all my customers?"**
   - Should show: ~8 high-risk, ~9 medium-risk, ~8 low-risk

2. **"List the top 5 high-risk customers"**
   - Should show companies like Acme Software Solutions, TechNova Systems, etc.

3. **"Show churn trend over 6 months"**
   - Should show increasing trend (more high-risk customers over time)

4. **"What's the churn risk for Acme Software Solutions?"**
   - Should show high risk with specific factors

5. **"Churn risks for tech industry customers"**
   - Should show Technology industry analysis

## Verify Data Was Created

Check in Salesforce:
- **Accounts**: Setup → Object Manager → Account → See all records
- **Customer Success Metrics**: App Launcher → Customer Success Metrics
- **Cases**: Cases tab
- **Opportunities**: Opportunities tab

You should see 25 accounts with realistic company names!

