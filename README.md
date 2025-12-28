# Salesforce Adoption Agent

## Purpose

The **Salesforce Adoption Agent** is designed to **fully onboard users into Salesforce** and ensure they achieve maximum value from their Salesforce investment. This agent helps organizations:

- **Prevent user abandonment** by providing proactive guidance and support during the critical onboarding phase
- **Maximize Salesforce ROI** by ensuring users are properly trained, engaged, and utilizing the platform effectively
- **Protect Salesforce investment** by identifying at-risk users early and providing targeted interventions
- **Accelerate time-to-value** through automated onboarding workflows and success metrics tracking

### The Problem We Solve

Many organizations invest heavily in Salesforce licenses and implementation, but struggle with:
- **Low user adoption rates** leading to wasted licenses and investment
- **Incomplete onboarding** resulting in users abandoning the platform
- **Missed ROI** due to underutilization of Salesforce capabilities
- **Churn risk** from users who don't see value in the platform

### Our Solution

This agent provides intelligent, automated customer success management that:
- Tracks user engagement and adoption metrics in real-time
- Identifies users at risk of abandonment before they churn
- Provides proactive guidance and support to ensure successful onboarding
- Measures and reports on Salesforce ROI to demonstrate value
- Automates intervention workflows to re-engage at-risk users

## Key Features

### 1. Sales Team Activity Tracking
- Monitor sales team login frequency and Salesforce utilization
- Track feature adoption and usage metrics by your sales team
- Identify when sales team is underutilizing Salesforce (login activity drops)

### 2. Salesforce Utilization Risk Analysis
- Calculate risk scores based on sales team login activity, support tickets, and engagement
- Early warning system for Salesforce underutilization
- Predictive analytics to prevent license waste and ensure full capacity usage
- Visual utilization dashboard with charts and metrics for all team members
- Bulk analysis of all active users (up to 2000 users) with detailed utilization scores

### 3. ROI Measurement
- Track Salesforce utilization and value metrics
- Generate reports on platform adoption and ROI
- Demonstrate investment protection and value realization
- Calculate ROI scores per user based on engagement and feature usage
- Aggregate ROI metrics across entire team

### 4. Automated Interventions
- Trigger automated workflows for at-risk users
- Provide personalized guidance and training resources
- Escalate to customer success teams when needed

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Salesforce CLI** - Install from [Salesforce CLI Setup Guide](https://developer.salesforce.com/tools/salesforcecli)
   ```bash
   # Check if installed
   sf --version
   # or for older versions
   sfdx --version
   ```

2. **Git** (optional) - For version control
   ```bash
   git --version
   ```

## Required Salesforce Orgs

To publish to AppExchange, you need:

1. **Dev Hub Org** - Your production org or a separate Developer Edition org
   - Enable Dev Hub: Setup → Dev Hub → Enable Dev Hub

2. **Namespace Org** - Required for managed packages
   - Sign up at: https://developer.salesforce.com/signup
   - Register a namespace: Setup → Create → Packages → Namespace Registration
   - **Important**: Choose your namespace carefully - it cannot be changed!

3. **Test/Development Org** - Use scratch orgs for development

## Initial Setup

### Step 1: Authenticate with your Dev Hub
```bash
sf org login web --alias DevHub --set-default-dev-hub
```

### Step 2: Authenticate with your Namespace Org
```bash
sf org login web --alias NamespaceOrg
```

### Step 3: Register Namespace (if not already done)
1. Log into your Namespace org in the browser
2. Go to Setup → Create → Packages → Namespace Registration
3. Register your namespace (e.g., `csa` or `customersuccess`)
4. **Note**: Update `sfdx-project.json` with your namespace once registered

### Step 4: Update Project Configuration
Edit `sfdx-project.json` and set your namespace:
```json
{
  "namespace": "your_namespace_here"
}
```

### Step 5: Create Scratch Org for Development
```bash
sf org create scratch --definition-file config/project-scratch-def.json --alias CustomerSuccessDev --set-default
```

### Step 6: Deploy to Scratch Org
```bash
sf project deploy start
```

## Project Structure

```
Salesforce Agent/
├── force-app/
│   └── main/
│       ├── default/
│       │   ├── classes/          # Apex classes for churn risk analysis and onboarding
│       │   ├── triggers/         # Apex triggers
│       │   ├── lwc/              # Lightning Web Components for dashboards
│       │   ├── flows/            # Flow definitions for automated onboarding
│       │   └── objects/          # Custom objects for success metrics
│       └── test/                 # Test classes
├── sfdx-project.json             # Salesforce project configuration
└── README.md                     # This file
```

## Core Components

### Apex Classes
- **ChurnRiskAnalyzer** - Analyzes user behavior to identify abandonment risk
- **ChurnRiskCalculator** - Calculates churn risk scores based on multiple factors
- **ChurnRiskCalculatorTest** - Test class for ChurnRiskCalculator
- **CustomerSuccessAgentController** - Main controller for onboarding and success tracking
- **CustomerSuccessAgentControllerTest** - Test class for CustomerSuccessAgentController
- **CustomerSuccessDataGenerator** - Generates test data for development
- **TeamUtilizationCalculator** - Calculates Salesforce utilization and ROI based on team member activity
- **TeamUtilizationDataGenerator** - Generates test data for team utilization metrics
- **TestUserGenerator** - Utility class for generating test users

### Lightning Web Components
- **churnRiskDashboard** - Visual dashboard showing churn risk metrics and user health
- **customerSuccessAgent** - Main UI component for managing user onboarding and success
- **utilizationDashboard** - Visual dashboard showing team utilization metrics, ROI scores, and risk distribution

### Custom Objects
- **CustomerSuccessMetric__c** - Stores user engagement and adoption metrics
- **TeamUtilizationMetric__c** - Stores team utilization metrics including login counts, engagement scores, and ROI scores
- **Account.Customer_Tier__c** - Tracks customer tier for ROI analysis

## Development Workflow

### Run Tests
**Important**: Ensure at least 75% code coverage for all Apex classes before packaging!
```bash
sf apex run test --test-level RunLocalTests --result-format human --code-coverage --wait 10
```

### Deploy to Scratch Org
```bash
sf project deploy start
```

### Retrieve Changes from Scratch Org
```bash
sf project retrieve start
```

## Creating Your Managed Package

### Step 1: Create the Package
This is a one-time setup. Do this in your Namespace org via the browser:
1. Log into your Namespace org
2. Go to Setup → App Manager → New Lightning App
3. Setup → Create → Packages → New Package
4. Enter package name: "Customer Success Agent"
5. Select your namespace
6. Save

### Step 2: Add Components to Package
1. In Package Manager, click on your package
2. Click "Add" to add components (classes, objects, components, etc.)
3. Add all your components

### Step 3: Create Package Version (via CLI)
```bash
# Authenticate with Dev Hub
sf org login web --alias DevHub --set-default-dev-hub

# Create package version
sf package version create --package "Customer Success Agent" --installation-key-bypass --wait 10 --code-coverage

# Note the Package Version ID (starts with 04t...) - you'll need this!
```

### Step 4: Verify Package Installation
Test installing your package in a fresh scratch org:
```bash
sf package install --package "04tXXXXXXXXXXXXXXX" --wait 10 --publish-wait 10
```

## Publishing to AppExchange

### Step 1: Create AppExchange Listing
1. Go to https://partners.salesforce.com
2. Log in with your Partner account (register if needed)
3. Go to Publishing → AppExchange Listings → New Listing
4. Fill out all required information:
   - App name and description (emphasize onboarding and ROI protection)
   - Logo and screenshots
   - Installation instructions
   - Support information

### Step 2: Submit for Security Review
1. In Partner Community, go to Publishing → Security Review
2. Submit your package version ID
3. Complete the security questionnaire
4. Pay security review fee (if applicable)
5. Wait for security review approval (typically 2-4 weeks)

### Step 3: Publish to AppExchange
Once security review is approved:
1. Go to your listing in Partner Community
2. Update listing status to "Published"
3. Your app will appear on AppExchange!

## Important Requirements for AppExchange

- **Code Coverage**: Minimum 75% for all Apex code
- **Test Classes**: All Apex classes must have corresponding test classes
- **Security**: Follow Salesforce security best practices
- **Documentation**: Provide clear installation and usage documentation
- **Support**: Provide support contact information
- **License**: Define your licensing model (free, paid, freemium)

## Use Cases

### For Salesforce Administrators
- Monitor sales team adoption and Salesforce utilization across your organization
- Identify when sales team login activity drops (indicating underutilization)
- Demonstrate Salesforce ROI to leadership by tracking usage
- Prevent license waste by ensuring sales team is using Salesforce at full capacity

### For Customer Success Teams
- Track sales team onboarding progress and Salesforce adoption
- Receive alerts when sales team login activity drops (underutilization risk)
- Automate intervention workflows to re-engage sales team with Salesforce
- Measure Salesforce utilization metrics and ROI

### For Executives
- View high-level adoption and ROI dashboards
- Understand Salesforce investment utilization
- Make data-driven decisions about license allocation
- Protect against abandonment and churn

## Success Metrics

The agent tracks and reports on:
- **Sales Team Login Activity** - Tracks sales team login frequency to measure Salesforce utilization
- **Feature Adoption** - Which Salesforce features are being used by your sales team
- **Utilization Risk Score** - Predictive risk of Salesforce underutilization (based on login activity drops)
- **ROI Metrics** - Value realized from Salesforce investment based on actual usage
- **Onboarding Completion** - Percentage of sales team members fully onboarded to Salesforce
- **Time to Value** - How quickly sales team achieves value from Salesforce
- **Engagement Score** - Measures user engagement with Salesforce platform
- **Feature Usage Score** - Tracks which features are being utilized by each user
- **Active Days** - Number of days users are active in Salesforce
- **Overall Utilization Score** - Aggregate team utilization metric (0-100)
- **Risk Distribution** - Breakdown of users by risk level (High, Medium, Low)

## Resources

- [Salesforce Developer Documentation](https://developer.salesforce.com/docs)
- [Lightning Web Components](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/)
- [Salesforce Adoption Best Practices](https://help.salesforce.com/s/articleView?id=sf.adoption_best_practices.htm)

## Support

For questions, issues, or contributions related to this agent, please refer to the project documentation or contact the development team.

---

**Remember**: The goal of this agent is to ensure every Salesforce user is successfully onboarded, engaged, and realizing value from the platform. By preventing abandonment and maximizing ROI, we protect your Salesforce investment and ensure long-term success.
