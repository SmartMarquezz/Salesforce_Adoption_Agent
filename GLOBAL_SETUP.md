# Global Setup - Display Component Everywhere

The Customer Success Agent can now be displayed globally across all pages in your org using the **Utility Bar**.

## What is the Utility Bar?

The Utility Bar is a persistent panel at the bottom of the screen that appears on all Lightning pages. It's perfect for tools that need to be accessible everywhere, like our chat agent.

## Setup Instructions

### Step 1: Add Component to Utility Bar

1. **Go to Setup**
   - Click the ⚙️ **Setup** gear icon (top right)
   - Or navigate to: Setup

2. **Open App Manager**
   - In Quick Find, search for **"App Manager"**
   - Click **App Manager**

3. **Edit Your App**
   - Find the app you want to add the component to (usually "Sales" or "Service")
   - Click the **▼ dropdown** next to the app name
   - Select **Edit**

4. **Add Utility Item**
   - Scroll down to the **Utility Items** section
   - Click **Add Utility Item** (or the **+** button if there are existing items)
   - In the search box, type: **customerSuccessAgent**
   - Select **customerSuccessAgent** from the list
   - **Label**: "Customer Success Agent" (or any name you prefer)
   - **Icon**: Choose an icon (bot icon or any you like)
   - Click **Save**

5. **Activate the App**
   - Click **Save** at the top of the app editor
   - The Utility Bar will now appear at the bottom of all pages in that app

### Step 2: Verify It Works

1. Navigate to **any page** in your org (Home, Accounts, Contacts, etc.)
2. Look at the **bottom of the screen**
3. You should see a **bar with icons** - this is the Utility Bar
4. Click on the **Customer Success Agent** icon
5. The chat panel will open in the Utility Bar

## How It Works

- **Utility Bar**: Appears at the bottom of every Lightning page
- **Always Accessible**: No need to add it to individual pages
- **Persistent**: Stays available as you navigate between pages
- **Multiple Items**: You can have multiple utility items (our agent + other tools)

## Benefits of Utility Bar

✅ **Global Access**: Available on all pages automatically  
✅ **Persistent**: Doesn't require adding to each page  
✅ **Professional**: Standard Salesforce UI pattern  
✅ **Multi-App**: Can be added to multiple apps  
✅ **User-Specific**: Each user can pin/unpin items  

## Alternative: Still Works on Individual Pages

The component still works if added to individual pages via Lightning App Builder:
- It will show as a floating button when on those specific pages
- The Utility Bar version takes precedence and is available everywhere

## Troubleshooting

**If you don't see the Utility Bar:**
- Make sure you're in **Lightning Experience** (not Classic)
- Check that you activated the app after adding the utility item
- Try refreshing the page (F5 or Cmd+R)

**If you don't see the component in Utility Items list:**
- Make sure the component was deployed successfully
- Check: Setup → Custom Code → Lightning Components → Should see "customerSuccessAgent"
- If missing, redeploy: `sf project deploy start --target-org CustomerSuccessDev`

**If the component doesn't load:**
- Check browser console (F12) for errors
- Verify you have permission to use Lightning Components
- Make sure Lightning Experience is enabled

## Testing

1. Add the component to Utility Bar (steps above)
2. Navigate to **Home** → Should see utility bar at bottom
3. Navigate to **Accounts** → Utility bar still visible
4. Navigate to **Contacts** → Utility bar still visible
5. Click the Customer Success Agent icon → Chat opens
6. Ask: "What is the churn risk?" → Dashboard displays

## Icon Recommendation

When adding to Utility Bar, I recommend using:
- Icon: **Bot** or **Chat**
- Label: **Customer Success** or **CS Agent**
- This makes it easily recognizable

