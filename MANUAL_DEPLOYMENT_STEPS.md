# 📋 Manual Deployment Steps - Complete Guide

## ✅ Prerequisites
- Logged into: https://hedgeserv2.lightning.force.com
- Admin permissions

---

## Step 1: Create Custom Object (5 minutes)

### 1.1 Create the Object
1. **Setup** → **Object Manager** → **Create** → **Custom Object**
2. Fill in:
   - **Label:** `Team Utilization Metric`
   - **Plural Label:** `Team Utilization Metrics`
   - **Object Name:** `TeamUtilizationMetric` (auto-filled)
   - **Record Name:** Auto Number
   - **Format:** `TUM-{0000}`
   - **Starting Number:** `1`
3. Click **Save**

### 1.2 Add Fields (7 fields total)

Click **Fields & Relationships** → **New** for each:

**Field 1: User** (Lookup)
- Data Type: **Lookup Relationship**
- Related To: **User**
- Field Label: `User`
- Required: ✅ Yes
- Click **Next** → **Next** → **Save**

**Field 2: Metric Date**
- Data Type: **Date**
- Field Label: `Metric Date`
- Required: ✅ Yes
- Click **Next** → **Save**

**Field 3: Login Count**
- Data Type: **Number**
- Field Label: `Login Count`
- Length: `18`, Decimals: `0`
- Click **Next** → **Save**

**Field 4: Active Days**
- Data Type: **Number**
- Field Label: `Active Days`
- Length: `18`, Decimals: `0`
- Click **Next** → **Save**

**Field 5: Feature Usage Score**
- Data Type: **Number**
- Field Label: `Feature Usage Score`
- Length: `18`, Decimals: `0`
- Click **Next** → **Save**

**Field 6: Engagement Score**
- Data Type: **Number**
- Field Label: `Engagement Score`
- Length: `18`, Decimals: `0`
- Click **Next** → **Save**

**Field 7: ROI Score**
- Data Type: **Number**
- Field Label: `ROI Score`
- Length: `18`, Decimals: `2`
- Click **Next** → **Save**

✅ **Custom Object Created!**

---

## Step 2: Create Apex Classes (10 minutes)

### 2.1 Open Developer Console
**Setup** → **Developer Console**

### 2.2 Create TeamUtilizationCalculator

1. **File** → **New** → **Apex Class**
2. **Name:** `TeamUtilizationCalculator`**
3. Click **OK**
4. **Delete all code** in editor
5. **Open file:** `CODE_TO_COPY/TeamUtilizationCalculator.txt`
6. **Copy entire content** and paste into Developer Console
7. Click **Save** (Ctrl+S / Cmd+S)

### 2.3 Create TeamUtilizationDataGenerator

1. **File** → **New** → **Apex Class**
2. **Name:** `TeamUtilizationDataGenerator`
3. Click **OK**
4. **Delete all code**
5. **Open file:** `CODE_TO_COPY/TeamUtilizationDataGenerator.txt`
6. **Copy entire content** and paste
7. Click **Save**

### 2.4 Update CustomerSuccessAgentController

1. **File** → **Open** → **Apex Classes** → **CustomerSuccessAgentController**
2. Click **Open**
3. **Select all** (Ctrl+A / Cmd+A) and **Delete**
4. **Open file:** `CODE_TO_COPY/CustomerSuccessAgentController.txt`
5. **Copy entire content** and paste
6. Click **Save**

✅ **All Classes Created/Updated!**

---

## Step 3: Generate Test Data (2 minutes)

1. In **Developer Console**, click **Debug** → **Open Execute Anonymous Window**
2. Check ✅ **"Open Log"**
3. Paste this code:
```apex
TeamUtilizationDataGenerator.generateTestData();
```
4. Click **Execute**
5. Check **Log** tab - should see success message

✅ **Test Data Generated!**

---

## Step 4: Verify Deployment

### Check Custom Object
- **Setup** → **Object Manager** → **Team Utilization Metric** → **Fields & Relationships**
- Should see 7 fields ✅

### Check Apex Classes
- **Setup** → **Apex Classes**
- Should see:
  - ✅ TeamUtilizationCalculator
  - ✅ TeamUtilizationDataGenerator
  - ✅ CustomerSuccessAgentController

### Check Test Data
- **Setup** → **Object Manager** → **Team Utilization Metric** → **Records**
- Should see metrics for users ✅

---

## Step 5: Test the Agent

Open chat agent and try:

1. **"What is our team utilization?"**
   - Shows utilization scores and ROI

2. **"Show me users who need training"**
   - Lists users with low utilization

3. **"What is our ROI with Salesforce?"**
   - Calculates ROI

4. **"Generate test data"**
   - Creates more test data

---

## Troubleshooting

**Error: "Class not found"**
- Make sure you saved the class
- Check Setup → Apex Classes

**Error: "Object not found"**
- Make sure custom object was created
- Check Setup → Object Manager

**Error: "No active users found"**
- Make sure you have active Users
- Setup → Users → Check for active users

**No data showing**
- Generate test data first (Step 3)
- Check that metrics exist

---

## ✅ Success!

You're all set! The system is now tracking your team's Salesforce utilization and calculating ROI.

**Next Steps:**
1. Review utilization scores
2. Identify users needing training
3. Calculate ROI metrics
4. Schedule training sessions

---

**All code files are in:** `CODE_TO_COPY/` folder for easy copy/paste!
