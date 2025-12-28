# 🧪 Testing Guide - Salesforce Adoption Agent

## Quick Start Testing

### Step 1: Generate Test Data

First, you need to create test data so the agent has something to analyze.

#### Option A: Using Developer Console (Recommended)

1. **Open Developer Console**
   - Click the ⚙️ **Setup** gear icon (top right)
   - In Quick Find, type: **"Developer Console"**
   - Click **Developer Console**

2. **Open Execute Anonymous Window**
   - In Developer Console, go to **Debug** → **Open Execute Anonymous Window**

3. **Paste and Execute**
   ```apex
   TeamUtilizationDataGenerator.generateTestData();
   ```
   - Check ✅ **"Open Log"** (to see results)
   - Click **Execute**

4. **Verify Data Created**
   - You should see: `"Test data generated successfully for X users"`
   - Check the log for any errors

#### Option B: Using Anonymous Apex (Setup)

1. **Setup** → **Apex Classes**
2. Click **Execute Anonymous**
3. Paste the code above and click **Execute**

### Step 2: Access the Agent

#### Option A: Add to Utility Bar (Recommended - Available Everywhere)

1. **Setup** → **App Manager**
2. Find your app (e.g., "Sales") and click **▼** → **Edit**
3. Scroll to **Utility Items** section
4. Click **Add Utility Item** (or **+**)
5. Search for: **customerSuccessAgent**
6. Select it
7. **Label**: "Salesforce Adoption Agent"
8. **Icon**: Choose bot icon or any icon
9. Click **Save** → **Save** (top of page)

**Now the agent appears in the Utility Bar at the bottom of every page!**

#### Option B: Add to a Lightning Page

1. **Setup** → **Lightning App Builder**
2. Edit any page (Home, App, or Record page)
3. Drag **customerSuccessAgent** component onto the page
4. **Save** → **Activate**

### Step 3: Test Queries

Open the agent and try these queries:

#### ✅ Basic Queries

1. **"What is our team utilization?"**
   - Should show: Overall utilization score, ROI, risk breakdown

2. **"Show me users who need training"**
   - Should list: Users with low utilization scores

3. **"What is our ROI with Salesforce?"**
   - Should show: ROI calculation based on usage

4. **"Generate test data"**
   - Should create: More test data for testing

#### ✅ Advanced Queries

5. **"Overall team utilization"**
   - Alternative phrasing for utilization query

6. **"Users who need training"**
   - Alternative phrasing for training needs

7. **"ROI with Salesforce"**
   - Alternative phrasing for ROI query

### Step 4: Verify Results

#### Check the Data

1. **Setup** → **Object Manager** → **Team Utilization Metric**
2. Click **Records** tab
3. You should see records with:
   - User names
   - Login counts
   - Engagement scores
   - Metric dates

#### Check the Agent Response

The agent should respond with:
- ✅ Utilization scores (0-100)
- ✅ Risk levels (High/Medium/Low)
- ✅ User details
- ✅ ROI calculations
- ✅ Actionable insights

## Troubleshooting

### ❌ "No active users found"

**Problem:** No users in your org to generate data for

**Solution:**
1. **Setup** → **Users** → **Users**
2. Make sure you have at least 1 active user
3. Try generating data again

### ❌ "Too many SOQL queries"

**Problem:** This shouldn't happen (we fixed it!), but if it does:

**Solution:**
- The code is bulkified, but if you have thousands of users, try:
  ```apex
  TeamUtilizationCalculator.calculateOverallUtilization(50);
  ```
  (Limits to 50 users)

### ❌ Agent not appearing

**Problem:** Component not visible

**Solution:**
1. Check Utility Bar is enabled in your app
2. Check component is added to Utility Items
3. Refresh the page
4. Check browser console for errors

### ❌ No data showing

**Problem:** Agent responds but no data

**Solution:**
1. Generate test data first (Step 1)
2. Wait a few seconds for data to save
3. Try query again
4. Check Team Utilization Metric records exist

## Expected Results

### Query: "What is our team utilization?"

**Expected Response:**
```
📊 Overall Team Utilization

Utilization Score: 65.5%
Utilization Level: Medium
Total Users: 10
High Risk: 2 users
Medium Risk: 4 users
Low Risk: 4 users
Average ROI: 72.3%

Users needing attention:
• John Doe: 45% utilization (Medium Risk)
• Jane Smith: 30% utilization (High Risk)
```

### Query: "Show me users who need training"

**Expected Response:**
```
🎓 Users Who Need Training

The following users have low Salesforce utilization and may benefit from additional training:

1. Jane Smith
   - Utilization: 30%
   - Risk Level: High
   - Login Count: 5 (last month)
   - Recommendation: Schedule training session

2. John Doe
   - Utilization: 45%
   - Risk Level: Medium
   - Login Count: 12 (last month)
   - Recommendation: Review Salesforce features
```

## Testing Checklist

- [ ] Test data generated successfully
- [ ] Agent accessible (Utility Bar or Lightning Page)
- [ ] "What is our team utilization?" returns results
- [ ] "Show me users who need training" returns results
- [ ] "What is our ROI with Salesforce?" returns results
- [ ] "Generate test data" creates new data
- [ ] Team Utilization Metric records exist
- [ ] No errors in browser console
- [ ] Agent responses are formatted correctly

## Next Steps After Testing

Once testing is complete:

1. **Generate Real Data** - Replace test data with real user activity
2. **Customize Queries** - Add your own query patterns
3. **Set Up Automation** - Schedule regular data generation
4. **Train Users** - Use the agent to identify training needs
5. **Monitor ROI** - Track utilization improvements over time

## Need Help?

If you encounter issues:
1. Check browser console for errors (F12)
2. Check Developer Console logs
3. Verify all components are deployed
4. Ensure test data exists

---

**Happy Testing! 🚀**
