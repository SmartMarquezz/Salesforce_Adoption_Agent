# Install CLI & Authenticate - Quick Steps

## Step 1: Install Salesforce CLI (2 minutes)

### Option A: Download Installer (Easiest)
1. **Open this link:** https://developer.salesforce.com/tools/salesforcecli
2. Click **"Download for macOS"**
3. Open the downloaded `.pkg` file
4. Follow the installation wizard
5. **Verify:**
   ```bash
   sf --version
   ```

### Option B: If you have Homebrew
```bash
brew install salesforce-cli
```

### Option C: If you have Node.js
```bash
npm install -g @salesforce/cli
```

## Step 2: Run Authentication Script

After CLI is installed, run:

```bash
cd "/Users/ericmarquez/Salesforce Agent"
./authenticate-and-deploy.sh
```

This will:
1. ✅ Check if CLI is installed
2. ✅ Open browser for you to log in
3. ✅ Authenticate with your org
4. ✅ Deploy all components automatically
5. ✅ Show you next steps

## What Happens During Authentication

1. Script opens a browser window
2. You log in to Salesforce (hedgeserv2.my.salesforce.com)
3. You authorize the CLI to access your org
4. Script completes authentication
5. Script automatically deploys everything

## Manual Authentication (If Script Doesn't Work)

```bash
# Authenticate
sf org login web --alias MyOrg --instance-url https://hedgeserv2.my.salesforce.com --set-default

# Then deploy
sf project deploy start --source-dir force-app --target-org MyOrg
```

## After Deployment

1. **Generate Test Data:**
   - Developer Console → Execute Anonymous:
   ```apex
   TeamUtilizationDataGenerator.generateTestData();
   ```

2. **Test the Agent:**
   - "What is our team utilization?"
   - "Show me users who need training"

---

**Ready?** Install CLI first, then run the script!

