# Fix: Component Not Showing in Utility Items

If "customerSuccessAgent" doesn't appear in the Utility Items list, try these steps:

## Step 1: Search for the Component

In the Utility Items dropdown:
1. Click in the **search box** at the top (the one with the magnifying glass icon)
2. Type: **customerSuccessAgent** (or just **customerSuccess**)
3. The component should appear in the search results

## Step 2: Refresh the Page

1. Hard refresh the App Manager page:
   - **Windows**: Ctrl + Shift + R
   - **Mac**: Cmd + Shift + R
2. Or close and reopen the App Manager

## Step 3: Check Component Visibility Settings

The component should appear under **"Custom"** section (not "Custom - Managed"). 

If you still don't see it:
1. Go to **Setup** → **Custom Code** → **Lightning Components**
2. Search for "customerSuccessAgent"
3. Verify it shows:
   - **Exposed**: Yes
   - **Status**: Active

## Step 4: Alternative - Add via Setup Menu

If it still doesn't show in Utility Items dropdown:

1. **Setup** → **Custom Code** → **Lightning Components**
2. Find **customerSuccessAgent**
3. Click on it
4. Check that all targets are checked (especially UtilityBar)

## Step 5: Verify Component Metadata

The component IS deployed. To verify, run this in terminal:

```bash
sf data query --query "SELECT Id, MasterLabel, DeveloperName, IsExposed FROM LightningComponentBundle WHERE DeveloperName = 'customerSuccessAgent'" --target-org CustomerSuccessDev --use-tooling-api
```

It should show `IsExposed: true`

## Quick Fix: Try Typing in Search Box

The most common issue is that the component list needs to be filtered. In the Utility Items dropdown:
- **Click the search box**
- **Type: customerSuccess**
- It should appear immediately

