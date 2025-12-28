# Deploy Without CLI - Manual Deployment Guide

## ✅ You DON'T Need CLI!

You can deploy everything directly in Salesforce UI. Here's how:

## Option 1: Deploy via Setup UI (No CLI Needed)

### Step 1: Create Custom Object

1. **Go to:** https://hedgeserv2.lightning.force.com
2. **Setup** → **Object Manager** → **Create** → **Custom Object**
3. **Settings:**
   - **Label:** Team Utilization Metric
   - **Plural Label:** Team Utilization Metrics
   - **Object Name:** TeamUtilizationMetric
   - **Record Name:** Auto-Number
   - **Format:** TUM-{0000}
   - Click **Save**

4. **Add Fields:**
   - Click **Fields & Relationships** → **New**
   
   **Field 1: User**
   - **Data Type:** Lookup Relationship
   - **Related To:** User
   - **Field Name:** User
   - **Required:** ✅ Yes
   - Click **Next** → **Next** → **Save**
   
   **Field 2: Metric Date**
   - **Data Type:** Date
   - **Field Name:** Metric_Date
   - **Required:** ✅ Yes
   - Click **Next** → **Save**
   
   **Field 3: Login Count**
   - **Data Type:** Number
   - **Field Name:** Login_Count
   - **Length:** 18
   - **Decimal Places:** 0
   - Click **Next** → **Save**
   
   **Field 4: Active Days**
   - **Data Type:** Number
   - **Field Name:** Active_Days
   - **Length:** 18
   - **Decimal Places:** 0
   - Click **Next** → **Save**
   
   **Field 5: Feature Usage Score**
   - **Data Type:** Number
   - **Field Name:** Feature_Usage_Score
   - **Length:** 18
   - **Decimal Places:** 0
   - Click **Next** → **Save**
   
   **Field 6: Engagement Score**
   - **Data Type:** Number
   - **Field Name:** Engagement_Score
   - **Length:** 18
   - **Decimal Places:** 0
   - Click **Next** → **Save**
   
   **Field 7: ROI Score**
   - **Data Type:** Number
   - **Field Name:** ROI_Score
   - **Length:** 18
   - **Decimal Places:** 2
   - Click **Next** → **Save**

### Step 2: Create Apex Classes

1. **Setup** → **Apex Classes** → **New**

**Class 1: TeamUtilizationCalculator**
- Click **New**
- Copy entire content from: `force-app/main/default/classes/TeamUtilizationCalculator.cls`
- Paste into the editor
- Click **Save**

**Class 2: TeamUtilizationDataGenerator**
- Click **New**
- Copy entire content from: `force-app/main/default/classes/TeamUtilizationDataGenerator.cls`
- Paste into the editor
- Click **Save**

### Step 3: Update Controller

1. **Setup** → **Apex Classes**
2. Find **CustomerSuccessAgentController**
3. Click **Edit**
4. Replace entire content with updated version from: `force-app/main/default/classes/CustomerSuccessAgentController.cls`
5. Click **Save**

## Option 2: Use Developer Console (Easier for Code)

### For Apex Classes:

1. **Setup** → **Developer Console**
2. **File** → **New** → **Apex Class**
3. **Name:** TeamUtilizationCalculator
4. Copy content from the file
5. Click **Save**

Repeat for:
- TeamUtilizationDataGenerator
- Update CustomerSuccessAgentController (File → Open → Edit)

## Option 3: VS Code with Salesforce Extension

If you have VS Code:
1. Install "Salesforce Extension Pack"
2. Authorize your org (no CLI needed!)
3. Right-click `force-app` → **Deploy Source to Org**

## Verification

After deploying:

1. **Check Object:**
   - Setup → Object Manager → Team Utilization Metric ✅

2. **Check Classes:**
   - Setup → Apex Classes → Should see:
     - TeamUtilizationCalculator ✅
     - TeamUtilizationDataGenerator ✅

3. **Generate Test Data:**
   - Developer Console → Execute Anonymous:
   ```apex
   TeamUtilizationDataGenerator.generateTestData();
   ```

## Which Method is Best?

| Method | Speed | Difficulty | Best For |
|--------|-------|------------|----------|
| **Setup UI** | Slow | Easy | First time, learning |
| **Developer Console** | Medium | Easy | Quick code updates |
| **VS Code Extension** | Fast | Medium | Regular development |
| **CLI** | Fastest | Medium | Automation, CI/CD |

## Recommendation

**For your first deployment:** Use **Developer Console** (Option 2)
- Fast enough
- No CLI needed
- Easy to use
- Can copy/paste code directly

## Quick Steps (Developer Console Method)

1. ✅ Create custom object via Setup UI (Step 1 above)
2. ✅ Create classes via Developer Console (Step 2, Option 2)
3. ✅ Update controller via Developer Console
4. ✅ Generate test data
5. ✅ Test the agent

**Total time: ~15 minutes, no CLI needed!**

---

**TL;DR:** You can deploy everything manually in Salesforce UI. CLI is optional but makes it faster. Choose the method that works best for you!

