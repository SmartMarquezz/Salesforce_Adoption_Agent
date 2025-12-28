# Manual CLI Installation & Deployment Guide

## Step 1: Install Salesforce CLI

### Option A: Download macOS Installer (Easiest)
1. Go to: https://developer.salesforce.com/tools/salesforcecli
2. Click **"Download for macOS"**
3. Open the downloaded `.pkg` file
4. Follow the installation wizard
5. Verify installation:
   ```bash
   sf --version
   ```

### Option B: Install via Homebrew
```bash
brew install salesforce-cli
```

### Option C: Install via npm (if you have Node.js)
```bash
npm install -g @salesforce/cli
```

## Step 2: Authenticate with Your Org

After CLI is installed, authenticate:

```bash
cd "/Users/ericmarquez/Salesforce Agent"
sf org login web --alias MyOrg --set-default
```

This will:
- Open a browser window
- Ask you to log in to Salesforce
- Authorize the CLI

**Your org:** hedgeserv2.my.salesforce.com

## Step 3: Deploy All Components

Once authenticated, deploy everything:

```bash
cd "/Users/ericmarquez/Salesforce Agent"
sf project deploy start --source-dir force-app --target-org MyOrg
```

This deploys:
- ✅ `TeamUtilizationMetric__c` custom object
- ✅ `TeamUtilizationCalculator.cls`
- ✅ `TeamUtilizationDataGenerator.cls`
- ✅ Updated `CustomerSuccessAgentController.cls`

## Step 4: Verify Deployment

Check that everything deployed:

```bash
# Check custom object
sf data query --query "SELECT Id FROM CustomObject WHERE DeveloperName = 'TeamUtilizationMetric__c'" --use-tooling-api --target-org MyOrg

# Check Apex classes
sf data query --query "SELECT Id, Name FROM ApexClass WHERE Name IN ('TeamUtilizationCalculator', 'TeamUtilizationDataGenerator')" --use-tooling-api --target-org MyOrg
```

## Step 5: Generate Test Data

**Option A: Via Developer Console**
1. Go to **Setup** → **Developer Console**
2. **Debug** → **Open Execute Anonymous Window**
3. Paste and execute:
   ```apex
   TeamUtilizationDataGenerator.generateTestData();
   ```

**Option B: Via CLI**
```bash
sf apex run --file generate-test-data.apex --target-org MyOrg
```

Create `generate-test-data.apex`:
```apex
TeamUtilizationDataGenerator.generateTestData();
```

**Option C: Via Chat Agent**
- Open the chat agent in Salesforce
- Ask: "Generate test data"

## Step 6: Test the Agent

Open the chat agent and try these queries:

1. **"What is our team utilization?"**
   - Should show overall utilization score and ROI

2. **"Show me users who need training"**
   - Should list users with low utilization

3. **"What is our ROI with Salesforce?"**
   - Should show ROI calculation

4. **"Generate test data"**
   - Should create test metrics for users

## Troubleshooting

### CLI Not Found
```bash
# Add to PATH (if needed)
export PATH="$PATH:/usr/local/bin"
# Or restart terminal
```

### Authentication Failed
```bash
# Try again with different alias
sf org login web --alias MyOrg2
```

### Deployment Errors
- Check for compilation errors in the output
- Verify you have permission to create custom objects
- Ensure all required fields are included

### No Data Showing
- Make sure you generated test data first
- Verify you have active Users in your org
- Check that metrics were created:
  ```bash
  sf data query --query "SELECT COUNT() FROM TeamUtilizationMetric__c" --target-org MyOrg
  ```

## Quick Reference

```bash
# Check CLI version
sf --version

# List authenticated orgs
sf org list

# Set default org
sf config set target-org MyOrg

# Deploy everything
sf project deploy start --source-dir force-app --target-org MyOrg

# Check deployment status
sf project deploy report --target-org MyOrg
```

## Next Steps After Deployment

1. ✅ Generate test data
2. ✅ Test the agent queries
3. ✅ Review utilization scores
4. ✅ Identify users needing training
5. ✅ Calculate ROI metrics

---

**Need Help?** Check the deployment output for specific error messages.

