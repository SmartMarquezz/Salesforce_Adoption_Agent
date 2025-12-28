#!/bin/bash
# Quick Deployment Script
# Run this AFTER installing Salesforce CLI and authenticating

echo "🚀 Deploying User-Based Tracking System"
echo "========================================"
echo ""

# Check if sf CLI is available
if ! command -v sf &> /dev/null; then
    echo "❌ Salesforce CLI not found!"
    echo "Please install it first: https://developer.salesforce.com/tools/salesforcecli"
    exit 1
fi

# Get org alias or use default
ORG_ALIAS=${1:-MyOrg}

echo "📦 Deploying to org: $ORG_ALIAS"
echo ""

# Deploy everything
echo "Deploying all components..."
sf project deploy start \
    --source-dir force-app \
    --target-org "$ORG_ALIAS" \
    --wait 10

if [ $? -eq 0 ]; then
    echo ""
    echo "✅ Deployment successful!"
    echo ""
    echo "📊 Next Steps:"
    echo "1. Generate test data (see TESTING_GUIDE.md)"
    echo "2. Test the agent queries"
    echo "3. Review utilization scores"
    echo ""
    echo "Quick test data generation:"
    echo "  Developer Console → Execute Anonymous:"
    echo "  TeamUtilizationDataGenerator.generateTestData();"
else
    echo ""
    echo "❌ Deployment failed!"
    echo "Check the errors above and fix them."
    exit 1
fi

