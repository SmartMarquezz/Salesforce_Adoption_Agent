# How to Add Customer Success Agent to Your Org

The component has been deployed but needs to be added to your Lightning app to be visible.

## Option 1: Add to Utility Bar (Recommended - Shows Everywhere)

This makes the component available on ALL pages in your org.

### Steps:

1. **Open Setup**
   - Click the ⚙️ **Setup** gear icon (top right corner)
   - Or go to: https://hedgeserv2.lightning.force.com/lightning/setup/SetupHome/home

2. **Open App Manager**
   - In Quick Find (left sidebar), type: **"App Manager"**
   - Click **App Manager**

3. **Edit Your App**
   - Find the app you're using (usually "Sales", "Service", or "Salesforce")
   - Click the **▼ dropdown arrow** next to the app name
   - Select **Edit**

4. **Add Utility Item**
   - Scroll down to the **Utility Items** section
   - Click **Add Utility Item** (or the **+** button if there are existing items)
   - In the search box that appears, type: **customerSuccessAgent**
   - Select **customerSuccessAgent** from the list
   - **Label**: Enter "Customer Success Agent" (or any name you prefer)
   - **Icon**: Click the icon picker and choose an icon (recommend: **Bot** or **Chat**)
   - Click **Save**

5. **Save the App**
   - Click **Save** at the top right of the app editor
   - The component is now added to your Utility Bar!

6. **Verify It Works**
   - Go to any page in your org (Home, Accounts, etc.)
   - Look at the **bottom of the screen** - you should see the Utility Bar
   - Click the **Customer Success Agent** icon
   - The chat panel should open

## Option 2: Add to Lightning Home Page

If you prefer it on just the Home page:

1. **Go to Home Page**
   - Navigate to: https://hedgeserv2.lightning.force.com/lightning/page/home
   - Click the **⚙️ Setup gear** icon (top right) → **Edit Page**

2. **Add Component**
   - In the left panel, find **Custom** section
   - Look for **customerSuccessAgent**
   - Drag it onto the page (anywhere is fine)
   - Click **Save** (top right)
   - Click **Activate** (top right)
   - Choose which apps to activate for
   - Click **Save**

3. **View It**
   - Go back to the Home page
   - The floating bot button should appear in the bottom-right corner

## Troubleshooting

**If you don't see "customerSuccessAgent" in the component list:**

1. **Verify Component is Deployed:**
   - Setup → **Custom Code** → **Lightning Components**
   - Look for "customerSuccessAgent"
   - Status should show as "Exposed: Yes"

2. **If Missing, Redeploy:**
   ```bash
   sf project deploy start --target-org CustomerSuccessDev
   ```

**If component doesn't load:**

- Check browser console for errors (F12 → Console tab)
- Make sure you're in Lightning Experience (not Classic)
- Try hard refresh: Ctrl+Shift+R (Windows) or Cmd+Shift+R (Mac)

**If Utility Bar doesn't appear:**

- Utility Bar only appears in Lightning Experience
- Make sure you're not in Salesforce Classic
- Try a different page (Accounts, Contacts, etc.)

## Quick Check Commands

To verify everything is deployed correctly, run in Terminal:

```bash
# Check if component exists
sf data query --query "SELECT Id, MasterLabel, DeveloperName FROM LightningComponentBundle WHERE DeveloperName = 'customerSuccessAgent'" --target-org CustomerSuccessDev --use-tooling-api

# Check if Apex classes exist
sf data query --query "SELECT Id, Name FROM ApexClass WHERE Name LIKE 'CustomerSuccess%'" --target-org CustomerSuccessDev --use-tooling-api
```

