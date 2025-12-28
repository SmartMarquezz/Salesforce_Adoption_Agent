#!/bin/bash
# Authentication and Deployment Script

echo "🔐 Salesforce Authentication and Deployment"
echo "==========================================="
echo ""

# Check if CLI is installed
if command -v sf &> /dev/null; then
    echo "✅ Salesforce CLI found!"
    sf --version
    echo ""
elif command -v sfdx &> /dev/null; then
    echo "✅ Salesforce CLI (sfdx) found!"
    sfdx --version
    echo ""
    echo "Note: Using legacy sfdx command. Consider upgrading to 'sf' CLI."
    USE_SFDX=true
else
    echo "❌ Salesforce CLI not found!"
    echo ""
    echo "Please install it first:"
    echo "1. Go to: https://developer.salesforce.com/tools/salesforcecli"
    echo "2. Download macOS installer"
    echo "3. Run the installer"
    echo "4. Then run this script again"
    echo ""
    read -p "Press Enter to open the download page in your browser..."
    open "https://developer.salesforce.com/tools/salesforcecli"
    exit 1
fi

# Get org details
echo "Enter your org details:"
read -p "Org alias (e.g., MyOrg): " ORG_ALIAS
if [ -z "$ORG_ALIAS" ]; then
    ORG_ALIAS="MyOrg"
fi

echo ""
echo "🔐 Step 1: Authenticating..."
echo "This will open a browser window for you to log in."
echo "Your org: hedgeserv2.my.salesforce.com"
echo ""
read -p "Press Enter to start authentication..."

# Authenticate
if [ "$USE_SFDX" = true ]; then
    sfdx auth:web:login --alias "$ORG_ALIAS" --instance-url https://hedgeserv2.my.salesforce.com --set-default
else
    sf org login web --alias "$ORG_ALIAS" --instance-url https://hedgeserv2.my.salesforce.com --set-default
fi

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Authentication successful!"
    echo ""
    
    # Deploy
    echo "📦 Step 2: Deploying components..."
    echo ""
    
    if [ "$USE_SFDX" = true ]; then
        sfdx force:source:deploy --sourcepath force-app --targetusername "$ORG_ALIAS"
    else
        sf project deploy start --source-dir force-app --target-org "$ORG_ALIAS" --wait 10
    fi
    
    if [ $? -eq 0 ]; then
        echo ""
        echo "✅ Deployment successful!"
        echo ""
        echo "🧪 Step 3: Generate Test Data"
        echo "============================"
        echo ""
        echo "Run this in Developer Console (Execute Anonymous):"
        echo "TeamUtilizationDataGenerator.generateTestData();"
        echo ""
        echo "Or ask the chat agent: 'Generate test data'"
        echo ""
        echo "📊 Step 4: Test the Agent"
        echo "========================"
        echo "Try these queries:"
        echo "  - 'What is our team utilization?'"
        echo "  - 'Show me users who need training'"
        echo "  - 'What is our ROI with Salesforce?'"
    else
        echo ""
        echo "❌ Deployment failed. Check errors above."
        exit 1
    fi
else
    echo ""
    echo "❌ Authentication failed. Please try again."
    exit 1
fi

