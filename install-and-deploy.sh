#!/bin/bash
# Salesforce CLI Installation and Deployment Script

echo "🚀 Salesforce CLI Installation and Deployment"
echo "=============================================="
echo ""

# Check if sf CLI is already installed
if command -v sf &> /dev/null; then
    echo "✅ Salesforce CLI is already installed!"
    sf --version
else
    echo "📦 Installing Salesforce CLI..."
    echo ""
    echo "Please choose installation method:"
    echo "1. If you have Node.js/npm installed, run: npm install -g @salesforce/cli"
    echo "2. Download macOS installer from: https://developer.salesforce.com/tools/salesforcecli"
    echo "3. Or install via Homebrew: brew install salesforce-cli"
    echo ""
    read -p "Have you installed the CLI? (y/n): " installed
    
    if [ "$installed" != "y" ]; then
        echo "Please install Salesforce CLI first, then run this script again."
        exit 1
    fi
fi

echo ""
echo "🔐 Step 1: Authenticating with your org..."
echo "This will open a browser window for you to log in."
echo ""
read -p "Enter org alias (e.g., MyOrg): " org_alias

sf org login web --alias "$org_alias" --set-default

if [ $? -eq 0 ]; then
    echo "✅ Successfully authenticated!"
else
    echo "❌ Authentication failed. Please try again."
    exit 1
fi

echo ""
echo "📦 Step 2: Deploying to org..."
cd "$(dirname "$0")"

# Deploy the new custom object
echo "Deploying TeamUtilizationMetric__c object..."
sf project deploy start --source-dir force-app/main/default/objects/TeamUtilizationMetric__c --target-org "$org_alias"

# Deploy new Apex classes
echo "Deploying TeamUtilizationCalculator..."
sf project deploy start --source-dir force-app/main/default/classes/TeamUtilizationCalculator.cls --target-org "$org_alias"

echo "Deploying TeamUtilizationDataGenerator..."
sf project deploy start --source-dir force-app/main/default/classes/TeamUtilizationDataGenerator.cls --target-org "$org_alias"

# Deploy updated controller
echo "Deploying updated CustomerSuccessAgentController..."
sf project deploy start --source-dir force-app/main/default/classes/CustomerSuccessAgentController.cls --target-org "$org_alias"

# Deploy all at once (alternative)
echo ""
echo "Deploying all components..."
sf project deploy start --source-dir force-app --target-org "$org_alias"

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Deployment successful!"
    echo ""
    echo "🧪 Step 3: Generate Test Data"
    echo "Run this in Developer Console (Execute Anonymous):"
    echo "TeamUtilizationDataGenerator.generateTestData();"
    echo ""
    echo "Or ask the chat agent: 'Generate test data'"
    echo ""
    echo "📊 Step 4: Test the Agent"
    echo "Try these queries in the chat agent:"
    echo "  - 'What is our team utilization?'"
    echo "  - 'Show me users who need training'"
    echo "  - 'What is our ROI with Salesforce?'"
else
    echo "❌ Deployment failed. Check errors above."
    exit 1
fi

