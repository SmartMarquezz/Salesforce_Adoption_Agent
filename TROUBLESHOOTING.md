# Troubleshooting: Component Not Showing on Home Page

## Common Issues & Solutions

### 1. Lightning Experience Must Be Enabled ✅
**Check:**
- Look at the URL - it should say `/lightning/` not `/apex/` or `/one/one.app`
- If you see Classic (grey interface), you're in Salesforce Classic, not Lightning

**Fix:**
- Click your profile icon (top right) → **Switch to Lightning Experience**
- Or go to Setup → User Interface → **Enable Lightning Experience**

### 2. Component Not Activated on Home Page
**Check:**
1. Go to Setup → **Lightning App Builder**
2. Find **Home** page
3. Click the **down arrow** next to it → Check if it shows "Active" status

**Fix:**
1. Click **Edit** on the Home page
2. Make sure the component is on the page
3. Click **Save**
4. Click **Activate** (very important!)
5. Select which apps to activate for
6. Click **Save**

### 3. Component Not Visible in Component List
**If you can't find "customerSuccessAgent" in Lightning App Builder:**

**Check:**
- Setup → **Custom Code** → **Lightning Components**
- Look for "customerSuccessAgent" - should show as "Exposed" = Yes

**If not exposed:**
- The component might need to be redeployed
- Run: `sf project deploy start --target-org CustomerSuccessDev`

### 4. Home Page Not Set Up (Common in Scratch Orgs)
**Check:**
- Setup → **Lightning App Builder**
- If you don't see a "Home" page listed, you need to create one

**Fix - Create Home Page:**
1. Setup → **Lightning App Builder**
2. Click **New** (top right)
3. Select **Home Page**
4. Click **Next**
5. Name it "Home" 
6. Select a template (any is fine)
7. Click **Finish**
8. Drag your **customerSuccessAgent** component onto the page
9. Click **Save**
10. Click **Activate**
11. Select apps to activate for
12. Click **Save**

### 5. Clear Cache / Hard Refresh
**Try:**
- Hard refresh: **Ctrl+Shift+R** (Windows) or **Cmd+Shift+R** (Mac)
- Or: **Ctrl+F5** (Windows)
- Clear browser cache
- Try a different browser

### 6. Check Browser Console for Errors
1. Press **F12** (or right-click → Inspect)
2. Go to **Console** tab
3. Look for red error messages
4. Common errors:
   - "Component not found" = deployment issue
   - "Permission denied" = user permissions issue
   - "CORS error" = My Domain not set up

### 7. Verify Component Was Deployed
**Run this command:**
```bash
sf project deploy report --use-most-recent --target-org CustomerSuccessDev
```

**Or check in Setup:**
- Setup → **Apex Classes** → Should see your classes
- Setup → **Custom Code** → **Lightning Components** → Should see customerSuccessAgent

### 8. Check User Permissions
**Make sure your user has:**
- Access to Lightning Experience
- Permission to view custom objects (CustomerSuccessMetric__c)
- Permission to use Lightning Components

**Check:**
- Setup → **Users** → **Profiles** → Your Profile
- Make sure "Lightning Experience User" is checked

## Quick Test Without Home Page

If Home page is problematic, test on a Record page instead:

1. Go to any **Account** record
2. Click **⚙️ Setup gear** icon → **Edit Page**
3. Drag **customerSuccessAgent** onto the page
4. Click **Save**
5. Click **Activate**
6. Go back to the Account record
7. The bot button should appear

## Verify Component Works (Direct Test)

Test the backend without UI:

1. **Developer Console** → **Debug** → **Open Execute Anonymous Window**
2. Run:
```apex
// Test the controller directly
CustomerSuccessAgentController.AgentResponse response = 
    CustomerSuccessAgentController.processQuery('What is the churn risk?', null);
System.debug('Response Type: ' + response.type);
System.debug('Message: ' + response.message);
```

If this works, the backend is fine - issue is with component visibility/activation.

