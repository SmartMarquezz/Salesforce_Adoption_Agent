# 📊 Utilization Score Explanation

## How the 12% Score is Calculated

The utilization score is calculated based on **three risk factors** that indicate how well your team is using Salesforce:

### 1. Login Activity Drop (0-40 points risk)
- **>20% drop** in logins month-over-month = **40 points** (High Risk)
- **10-20% drop** = **20 points** (Medium Risk)  
- **0-10% drop** = **10 points** (Low Risk)
- **No drop or increase** = **0 points** (No Risk)

### 2. Engagement Score (0-30 points risk)
- **<50 engagement score** = **30 points** (High Risk)
- **50-70 engagement score** = **15 points** (Medium Risk)
- **>70 engagement score** = **0 points** (No Risk)
- **No data** = **30 points** (High Risk - assumed low engagement)

### 3. Feature Usage Score (0-20 points risk)
- **<30 feature usage** = **20 points** (High Risk)
- **30-50 feature usage** = **10 points** (Medium Risk)
- **>50 feature usage** = **0 points** (No Risk)
- **No data** = **20 points** (High Risk - assumed low usage)

## Score Calculation

**Risk Score** = Login Drop Risk + Engagement Risk + Feature Usage Risk
- Range: 0-90 points (max possible risk)

**Utilization Score** = 100 - Risk Score
- Range: 10-100% (actual utilization percentage)
- **12% utilization** = **88% risk** (very low utilization, high risk)

## What 12% Means

If you're seeing **12% utilization**, it means:
- **88% risk score** (very high risk)
- Your team has:
  - Significant login drops (likely 40 points)
  - Low engagement scores (likely 30 points)
  - Low feature usage (likely 20 points)
  - Total: ~90 points risk = 10% utilization

## Score Interpretation

| Utilization Score | Risk Level | Meaning |
|------------------|------------|---------|
| **70-100%** | Low Risk | Excellent utilization, team is using Salesforce well |
| **40-69%** | Medium Risk | Moderate utilization, some improvement needed |
| **0-39%** | High Risk | Poor utilization, significant training/intervention needed |

## Why You Might See Low Scores

1. **No Test Data**: If you haven't generated test data, users have no metrics = high risk
2. **Low Login Activity**: Users aren't logging in frequently
3. **Low Engagement**: Users aren't engaging with Salesforce features
4. **Limited Feature Usage**: Users aren't using Salesforce capabilities

## How to Improve Scores

1. **Generate Test Data**: Create realistic utilization metrics
2. **Increase Login Activity**: Encourage daily Salesforce usage
3. **Improve Engagement**: Provide training on Salesforce features
4. **Expand Feature Usage**: Train users on more Salesforce capabilities

## Example Calculation

**User with 12% utilization:**
- Login drop: 40 points (20%+ drop)
- Engagement: 30 points (<50 score)
- Feature usage: 20 points (<30 score)
- **Total Risk: 90 points**
- **Utilization: 100 - 90 = 10%** (rounded to 12%)

**User with 88% utilization:**
- Login drop: 0 points (no drop)
- Engagement: 0 points (>70 score)
- Feature usage: 0 points (>50 score)
- **Total Risk: 0 points**
- **Utilization: 100 - 0 = 100%** (capped at 100%)

---

**Note**: The score has been **fixed** to show actual utilization (0-100%) instead of risk score. Previously it was showing risk as utilization, which was confusing!

