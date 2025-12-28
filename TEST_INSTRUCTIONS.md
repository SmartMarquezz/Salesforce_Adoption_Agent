# Testing the Customer Success Agent

## Option 1: Add to Lightning Home Page (Recommended)

### Steps:
1. Click the **⚙️ Setup** gear icon (top right) → **Setup**
2. In Quick Find, search for **"Lightning App Builder"**
3. Click **"Lightning App Builder"**
4. Find and click on **"Home"** (or create a new App Page if Home isn't listed)
5. Click **Edit** (pencil icon)
6. Drag the **"customerSuccessAgent"** component from the left panel onto the page (anywhere on the page is fine)
7. Click **Save** (top right)
8. Click **Activate** (top right)
9. Choose which apps/pages to activate it on
10. Click **Save**

### Where to See It:
- Go to the **Home** tab in your Salesforce navigation
- Look for the **floating bot button** in the **bottom-right corner** of the page
- Click it to open the chat interface

## Option 2: Test via Developer Console (Quick Test)

1. Open **Developer Console** (Setup → Developer Console, or press Ctrl+E / Cmd+E)
2. Click **Debug** → **Open Execute Anonymous Window**
3. Paste and run:
```apex
// Generate test data first
CustomerSuccessDataGenerator.generateTestData();

// Then test the query
CustomerSuccessAgentController.AgentResponse response = 
    CustomerSuccessAgentController.processQuery('What is the churn risk?', null);
System.debug('Response: ' + response.message);
System.debug('Risk Score: ' + JSON.serialize(response.data));
```

## Option 3: Add to Any Lightning Record Page

1. Go to any **Account** record
2. Click the **⚙️ Setup** gear icon → **Edit Page**
3. Drag **"customerSuccessAgent"** onto the page
4. Click **Save**
5. Click **Activate**
6. The bot button will appear on that Account record page

## Visual Guide

After activation, you should see:
- **Floating button**: Blue circular button with bot icon in bottom-right
- **Chat panel**: Opens when you click the button
- **Dashboard**: Shows when you ask about churn risk

## Troubleshooting

**If you don't see the component:**
1. Make sure you activated it in Lightning App Builder
2. Check that you're on the correct page (Home tab for Home page)
3. Try refreshing the page (Ctrl+R / Cmd+R)
4. Check browser console for JavaScript errors (F12)

**If the button doesn't float:**
- The component uses fixed positioning - it should appear on top of other content
- Make sure it's actually on the page (check Lightning App Builder)

## Testing the Chat

1. Click the bot button
2. Type: "What is the churn risk I have right now within all my customers?"
3. Press Enter or click Send
4. View the dashboard with churn risk analysis

