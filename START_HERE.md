# 🚀 Start Here - Complete Setup Guide

## Quick Start (3 Steps)

### Step 1: Install Salesforce CLI ⏱️ 5 minutes

**Download from:** https://developer.salesforce.com/tools/salesforcecli

1. Click **"Download for macOS"**
2. Open the downloaded `.pkg` file
3. Follow installation wizard
4. Verify:
   ```bash
   sf --version
   ```

### Step 2: Authenticate & Deploy ⏱️ 2 minutes

```bash
cd "/Users/ericmarquez/Salesforce Agent"

# Authenticate (opens browser)
sf org login web --alias MyOrg --set-default

# Deploy everything
./deploy.sh MyOrg
```

Or manually:
```bash
sf project deploy start --source-dir force-app --target-org MyOrg
```

### Step 3: Generate Test Data & Test ⏱️ 3 minutes

**Generate Test Data:**
1. **Setup** → **Developer Console**
2. **Debug** → **Open Execute Anonymous Window**
3. Paste:
   ```apex
   TeamUtilizationDataGenerator.generateTestData();
   ```
4. Click **Execute**

**Test the Agent:**
- Open chat agent
- Ask: `"What is our team utilization?"`
- Ask: `"Show me users who need training"`

## What Gets Deployed

✅ **TeamUtilizationMetric__c** - Custom object for tracking user activity  
✅ **TeamUtilizationCalculator.cls** - Calculates utilization & ROI (bulkified)  
✅ **TeamUtilizationDataGenerator.cls** - Generates test data  
✅ **CustomerSuccessAgentController.cls** - Updated controller  

## Testing Queries

Try these in the chat agent:

1. **"What is our team utilization?"**
   - Shows overall utilization and ROI

2. **"Show me users who need training"**
   - Lists users with low utilization

3. **"What is our ROI with Salesforce?"**
   - Calculates ROI based on usage

4. **"Generate test data"**
   - Creates sample metrics

5. **"Generate low login activity test data"**
   - Creates low-activity scenarios

## Troubleshooting

### CLI Not Found
- Install from: https://developer.salesforce.com/tools/salesforcecli
- Or use: `brew install salesforce-cli` (if you have Homebrew)

### Authentication Failed
- Make sure you're logging into: **hedgeserv2.my.salesforce.com**
- Check browser popup blocker

### Deployment Errors
- Check error messages in output
- Verify you have permission to create custom objects
- See `MANUAL_CLI_INSTALL.md` for details

### No Data Showing
- Generate test data first (Step 3)
- Verify metrics exist: Setup → Object Manager → Team Utilization Metric

### SOQL Query Errors
- Should NOT happen with new code (fully bulkified)
- If it does, check that new classes are deployed (not old ones)

## Detailed Guides

- **MANUAL_CLI_INSTALL.md** - Detailed CLI installation steps
- **TESTING_GUIDE.md** - Complete testing instructions
- **QUICK_DEPLOY.md** - Alternative deployment methods
- **REFACTORING_COMPLETE.md** - What changed and why

## What This System Does

Tracks your **internal team's** Salesforce usage to:
- ✅ Measure **ROI** - Is Salesforce worth it?
- ✅ Identify **training needs** - Who needs help?
- ✅ Track **utilization** - Are we using it fully?
- ✅ Prevent **license waste** - Are licenses being used?

## Success Indicators

After deployment, you should see:
- ✅ No SOQL query limit errors
- ✅ Fast response times
- ✅ Accurate utilization scores (0-100%)
- ✅ ROI calculations
- ✅ Training needs identified

---

**Ready?** Follow the 3 steps above and you'll be up and running in 10 minutes!

