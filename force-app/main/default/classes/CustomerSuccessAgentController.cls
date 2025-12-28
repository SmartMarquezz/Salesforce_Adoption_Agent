/**
 * Salesforce Adoption Agent Controller
 * Handles natural language queries for team utilization and ROI analysis
 * Tracks Salesforce User activity to measure platform utilization and ROI
 */
public with sharing class CustomerSuccessAgentController {
    
    /**
     * Enhanced query processor with natural language understanding
     */
    @AuraEnabled(cacheable=false)
    public static AgentResponse processQuery(String query, Integer limitCount) {
        AgentResponse response = new AgentResponse();
        if (String.isBlank(query)) {
            response.type = 'text';
            response.message = 'I can help you analyze team Salesforce utilization and ROI. Try asking about:\n' +
                '• "What is our team utilization?"\n' +
                '• "Show me users who need training"\n' +
                '• "What is our ROI with Salesforce?"\n' +
                '• "Generate test data"';
            return response;
        }
        
        String lowerQuery = query.toLowerCase();
        
        // 1. Overall team utilization - Accept queries in ANY way
        if (matchesPattern(lowerQuery, new List<String>{
            'utilization', 'utiliz', 'team', 'users', 'roi', 'salesforce.*usage', 
            'adoption', 'usage', 'activity', 'engagement', 'performance', 
            'how.*team', 'what.*team', 'show.*team', 'analyze.*users',
            'all.*users', 'every.*user', 'everyone', 'all.*team'
        })) {
            try {
                // Analyze ALL users (pass null to get all)
                TeamUtilizationCalculator.UtilizationResult result = TeamUtilizationCalculator.calculateOverallUtilization(null);
                response.type = 'utilization';
                response.data = result;
                response.message = formatUtilizationMessage(result);
            } catch (Exception e) {
                response.type = 'text';
                response.message = 'Error calculating utilization: ' + e.getMessage();
            }
        }
        // 2. Specific customer query
        else if (matchesPattern(lowerQuery, new List<String>{'customer.*risk', 'churn.*customer', 'risk.*customer'})) {
            String customerName = extractCustomerName(query);
            if (String.isNotBlank(customerName)) {
                ChurnRiskAnalyzer.CustomerDetailResult detail = ChurnRiskAnalyzer.getCustomerDetail(customerName);
                if (String.isNotBlank(detail.error)) {
                    response.type = 'text';
                    response.message = detail.error;
                } else {
                    response.type = 'customerDetail';
                    response.data = detail;
                    response.message = formatCustomerDetailMessage(detail);
                }
            } else {
                response.type = 'text';
                response.message = 'Which customer would you like to analyze? Please specify the customer name.';
            }
        }
        // 3. Top risks
        else if (matchesPattern(lowerQuery, new List<String>{'top.*risk', 'high.*risk.*customer', 'list.*risk', 'top.*\\d+.*risk'})) {
            Integer topN = extractNumber(lowerQuery, 5);
            ChurnRiskAnalyzer.TopRisksResult topRisks = ChurnRiskAnalyzer.getTopRisks(topN);
            response.type = 'topRisks';
            response.data = topRisks;
            response.message = formatTopRisksMessage(topRisks);
        }
        // 4. Why/Reasons
        else if (matchesPattern(lowerQuery, new List<String>{'why.*risk', 'reason.*risk', 'factor.*risk', 'why.*customer'})) {
            String customerName = extractCustomerName(query);
            if (String.isNotBlank(customerName)) {
                ChurnRiskAnalyzer.CustomerDetailResult detail = ChurnRiskAnalyzer.getCustomerDetail(customerName);
                if (String.isBlank(detail.error) && detail.customer != null) {
                    response.type = 'customerDetail';
                    response.data = detail;
                    response.message = formatReasonsMessage(detail.customer);
                } else {
                    response.type = 'text';
                    response.message = detail.error != null ? detail.error : 'Customer not found';
                }
            } else {
                response.type = 'text';
                response.message = 'Which customer would you like to analyze? Please specify the customer name.';
            }
        }
        // 5. Trends
        else if (matchesPattern(lowerQuery, new List<String>{'trend', 'over.*month', 'last.*month', 'historical', 'over time'})) {
            Integer months = extractNumber(lowerQuery, 6);
            ChurnRiskAnalyzer.TrendResult trend = ChurnRiskAnalyzer.analyzeChurnTrend(months);
            response.type = 'trend';
            response.data = trend;
            response.message = formatTrendMessage(trend);
        }
        // 6. Predictions
        else if (matchesPattern(lowerQuery, new List<String>{'predict', 'forecast', 'next.*day', 'future.*risk'})) {
            String accountId = extractAccountId(query);
            if (String.isNotBlank(accountId)) {
                Integer days = extractNumber(lowerQuery, 30);
                ChurnRiskAnalyzer.PredictionResult prediction = ChurnRiskAnalyzer.predictChurn(Id.valueOf(accountId), days);
                response.type = 'prediction';
                response.data = prediction;
                response.message = formatPredictionMessage(prediction);
            } else {
                response.type = 'text';
                response.message = 'Please provide an Account ID for prediction. Example: "Predict churn for Account ID 001XX000004ABCD"';
            }
        }
        // 7. Segments
        else if (matchesPattern(lowerQuery, new List<String>{'industry', 'tier', 'segment', 'tech.*customer', 'enterprise.*customer'})) {
            String segmentField = extractSegmentField(lowerQuery);
            String segmentValue = extractSegmentValue(lowerQuery, segmentField);
            if (String.isNotBlank(segmentField) && String.isNotBlank(segmentValue)) {
                ChurnRiskAnalyzer.SegmentResult segment = ChurnRiskAnalyzer.analyzeBySegment(segmentField, segmentValue);
                if (String.isNotBlank(segment.error)) {
                    response.type = 'text';
                    response.message = segment.error;
                } else {
                    response.type = 'segment';
                    response.data = segment;
                    response.message = formatSegmentMessage(segment);
                }
            } else {
                response.type = 'text';
                response.message = 'Please specify the segment. Example: "Churn risks for tech industry customers" or "Enterprise tier churn risk"';
            }
        }
        // 8. Comparisons
        else if (matchesPattern(lowerQuery, new List<String>{'compare', 'vs', 'versus', 'q3.*q4', 'quarter.*quarter'})) {
            // Extract periods (simplified - defaults to last 3 months vs previous 3 months)
            ChurnRiskAnalyzer.ComparisonResult comparison = ChurnRiskAnalyzer.comparePeriods(3, 3);
            response.type = 'comparison';
            response.data = comparison;
            response.message = formatComparisonMessage(comparison);
        }
        // 9. Actions/Suggestions
        else if (matchesPattern(lowerQuery, new List<String>{'suggest', 'action', 'strategy', 'recommend', 'what.*do'})) {
            String customerName = extractCustomerName(query);
            if (String.isNotBlank(customerName)) {
                List<Account> accounts = [SELECT Id FROM Account WHERE Name = :customerName LIMIT 1];
                if (!accounts.isEmpty()) {
                    List<ChurnRiskAnalyzer.ActionSuggestion> suggestions = 
                        ChurnRiskAnalyzer.getActionSuggestions(accounts[0].Id);
                    response.type = 'actions';
                    response.data = suggestions;
                    response.message = formatActionsMessage(suggestions, customerName);
                } else {
                    response.type = 'text';
                    response.message = 'Customer not found: ' + customerName;
                }
            } else {
                response.type = 'text';
                response.message = 'Which customer would you like action suggestions for? Please specify the customer name.';
            }
        }
        // 2. Users needing training - Accept queries in ANY way
        else if (matchesPattern(lowerQuery, new List<String>{
            'training', 'need.*training', 'users.*training', 'who.*training',
            'low.*utilization', 'underutiliz', 'help.*users', 'support.*users'
        })) {
            try {
                // Analyze ALL users
                TeamUtilizationCalculator.UtilizationResult result = TeamUtilizationCalculator.calculateOverallUtilization(null);
                List<TeamUtilizationCalculator.UserUtilizationDetail> needsTraining = new List<TeamUtilizationCalculator.UserUtilizationDetail>();
                for (TeamUtilizationCalculator.UserUtilizationDetail detail : result.userDetails) {
                    if (detail.needsTraining) {
                        needsTraining.add(detail);
                    }
                }
                response.type = 'text';
                response.message = formatTrainingNeedsMessage(needsTraining, result);
            } catch (Exception e) {
                response.type = 'text';
                response.message = 'Error finding users needing training: ' + e.getMessage();
            }
        }
        // 3. Create test users
        else if (matchesPattern(lowerQuery, new List<String>{'create.*user', 'generate.*user', 'add.*user', 'new.*user'})) {
            try {
                TestUserGenerator.generateTestUsers();
                response.type = 'text';
                response.message = '✅ Test users created successfully!\n\n' +
                    'Created test users with Standard User profile (up to 5 users, or until license limit).\n\n' +
                    'You can now generate test data by asking: "Generate test data"';
            } catch (Exception e) {
                response.type = 'text';
                String errorMsg = e.getMessage();
                if (errorMsg.contains('LICENSE_LIMIT_EXCEEDED') || errorMsg.contains('License limit')) {
                    errorMsg = '❌ License Limit Exceeded\n\n' +
                        'Your Salesforce org has reached its user license limit.\n\n' +
                        'Options:\n' +
                        '• Use existing users for testing\n' +
                        '• Free up licenses by deactivating unused users\n' +
                        '• Contact your Salesforce admin to purchase more licenses\n\n' +
                        'You can still generate test data with existing users by asking: "Generate test data"';
                } else {
                    errorMsg = '❌ Error creating test users: ' + errorMsg;
                }
                response.message = errorMsg;
            }
        }
        // 4. Generate test data
        else if (matchesPattern(lowerQuery, new List<String>{'generate.*test.*data', 'create.*test.*data', 'generate.*data'})) {
            if (matchesPattern(lowerQuery, new List<String>{'low.*login', 'low.*activity', 'underutilization'})) {
                // Generate low login activity test data
                try {
                    // Check prerequisites
                    Schema.SObjectType objType = Schema.getGlobalDescribe().get('TeamUtilizationMetric__c');
                    if (objType == null) {
                        response.type = 'text';
                        response.message = '❌ Error: TeamUtilizationMetric__c object not found. Please deploy it first.';
                        return response;
                    }
                    
                    List<User> users = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
                    if (users.isEmpty()) {
                        response.type = 'text';
                        response.message = '❌ Error: No active users found. Please ensure you have active users.';
                        return response;
                    }
                    
                    TeamUtilizationDataGenerator.generateLowActivityTestData();
                    // Just show confirmation message, don't show dashboard
                    response.type = 'text';
                    response.message = '✅ Low login activity test data generated successfully!\n\n' +
                        'Created metrics for active users with declining login activity patterns.\n\n' +
                        'To view the dashboard, ask: "What is our team utilization?" or "Show me all users"';
                } catch (Exception e) {
                    response.type = 'text';
                    String errorMsg = '❌ Error generating low login activity test data: ' + e.getMessage();
                    if (e.getMessage().contains('SObject type') && e.getMessage().contains('is not supported')) {
                        errorMsg += '\n\n⚠️ The TeamUtilizationMetric__c object may not be deployed.';
                    } else if (e.getMessage().contains('No active users')) {
                        errorMsg += '\n\n⚠️ Please ensure you have active users in your org.';
                    }
                    errorMsg += '\n\nFor detailed troubleshooting, see TROUBLESHOOT_TEST_DATA.md';
                    response.message = errorMsg;
                }
            } else {
                // Generate regular test data
                try {
                    // First check if object exists
                    Schema.SObjectType objType = Schema.getGlobalDescribe().get('TeamUtilizationMetric__c');
                    if (objType == null) {
                        response.type = 'text';
                        response.message = '❌ Error: TeamUtilizationMetric__c object not found.\n\n' +
                            'Please deploy the custom object first:\n' +
                            '1. Go to Setup → Object Manager\n' +
                            '2. Verify "Team Utilization Metric" exists\n' +
                            '3. If not, deploy: sf project deploy start --source-dir force-app/main/default/objects/TeamUtilizationMetric__c';
                        return response;
                    }
                    
                    // Check if user has permission
                    Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
                    if (!objDescribe.isCreateable()) {
                        response.type = 'text';
                        response.message = '❌ Error: No permission to create TeamUtilizationMetric__c records.\n\n' +
                            'Please check your profile permissions:\n' +
                            '1. Setup → Profiles → Your Profile\n' +
                            '2. Object Settings → Team Utilization Metric\n' +
                            '3. Set to Read/Write';
                        return response;
                    }
                    
                    // Check for active users
                    List<User> users = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
                    if (users.isEmpty()) {
                        response.type = 'text';
                        response.message = '❌ Error: No active users found.\n\n' +
                            'Please ensure you have at least one active user:\n' +
                            '1. Setup → Users → Users\n' +
                            '2. Verify active users exist\n' +
                            '3. Create or activate a user if needed';
                        return response;
                    }
                    
                    // Generate the data
                    TeamUtilizationDataGenerator.generateTestData();
                    // Just show confirmation message, don't show dashboard
                    response.type = 'text';
                    response.message = '✅ Test data generated successfully!\n\n' +
                        'Created utilization metrics for active users (up to 10 users).\n\n' +
                        'To view the dashboard, ask: "What is our team utilization?" or "Show me all users"';
                } catch (Exception e) {
                    response.type = 'text';
                    String errorMsg = '❌ Error generating test data: ' + e.getMessage();
                    if (e.getMessage().contains('SObject type') && e.getMessage().contains('is not supported')) {
                        errorMsg += '\n\n⚠️ The TeamUtilizationMetric__c object may not be deployed.\n' +
                            'Please deploy it: sf project deploy start --source-dir force-app --target-org YourOrg';
                    } else if (e.getMessage().contains('No active users')) {
                        errorMsg += '\n\n⚠️ Please ensure you have active users in your org.';
                    } else if (e.getMessage().contains('Insufficient access')) {
                        errorMsg += '\n\n⚠️ Please check your profile permissions for Team Utilization Metric object.';
                    }
                    errorMsg += '\n\nFor detailed troubleshooting, see TROUBLESHOOT_TEST_DATA.md';
                    response.message = errorMsg;
                }
            }
        }
        // 4. Default/fallback - analyze all users for any query
        else {
            // Try overall utilization as fallback - analyze ALL users
            try {
                TeamUtilizationCalculator.UtilizationResult result = TeamUtilizationCalculator.calculateOverallUtilization(null);
                response.type = 'utilization';
                response.data = result;
                response.message = formatUtilizationMessage(result);
            } catch (Exception e) {
                response.type = 'text';
                response.message = 'Error: ' + e.getMessage() + '\n\nTry asking: "Generate test data" to create sample data first.';
            }
        }
        
        return response;
    }
    
    // Pattern matching helper
    private static Boolean matchesPattern(String query, List<String> patterns) {
        for (String pattern : patterns) {
            // Remove wildcards and check if pattern exists in query
            String cleanPattern = pattern.replace('*', '');
            if (query.contains(cleanPattern)) {
                return true;
            }
        }
        return false;
    }
    
    // Extract customer name from query
    private static String extractCustomerName(String query) {
        // Try to find "Customer X" or "for X" patterns
        Pattern p = Pattern.compile('(?i)(?:customer|for|about|risk.*for)\\s+([A-Z][a-zA-Z0-9\\s]+?)(?:\\?|\\.|$|risk|churn)');
        Matcher m = p.matcher(query);
        if (m.find() && m.groupCount() > 0) {
            String name = m.group(1).trim();
            // Remove common stop words
            name = name.replaceAll('(?i)\\b(the|a|an|is|are|was|were|this|that)\\b', '').trim();
            if (name.length() > 2) {
                return name;
            }
        }
        return null;
    }
    
    // Extract number from query
    private static Integer extractNumber(String query, Integer defaultValue) {
        Pattern p = Pattern.compile('\\b(\\d+)\\b');
        Matcher m = p.matcher(query);
        if (m.find()) {
            return Integer.valueOf(m.group(1));
        }
        return defaultValue;
    }
    
    // Extract Account ID from query
    private static String extractAccountId(String query) {
        Pattern p = Pattern.compile('(?i)(?:account\\s+id|id)\\s+([0-9a-zA-Z]{15,18})');
        Matcher m = p.matcher(query);
        if (m.find() && m.groupCount() > 0) {
            return m.group(1);
        }
        return null;
    }
    
    // Extract segment field (industry, tier, etc.)
    private static String extractSegmentField(String query) {
        if (query.contains('industry')) return 'Industry';
        if (query.contains('tier')) return 'Tier';
        return null;
    }
    
    // Extract segment value
    private static String extractSegmentValue(String query, String field) {
        if (field == 'Industry') {
            List<String> industries = new List<String>{'tech', 'technology', 'healthcare', 'finance', 'manufacturing', 'retail'};
            for (String ind : industries) {
                if (query.contains(ind)) {
                    return ind.substring(0, 1).toUpperCase() + ind.substring(1);
                }
            }
        } else if (field == 'Tier') {
            if (query.contains('enterprise')) return 'Enterprise';
            if (query.contains('mid-market')) return 'Mid-Market';
            if (query.contains('smb')) return 'SMB';
        }
        return null;
    }
    
    // Format messages
    private static String formatChurnRiskMessage(ChurnRiskCalculator.ChurnRiskResult result) {
        String message = 'Overall Churn Risk: ' + result.overallRiskLevel + ' (' + result.overallRiskScore + '%)\n\n';
        message += 'Risk Breakdown:\n';
        message += '• High Risk: ' + result.highRiskCount + ' customers\n';
        message += '• Medium Risk: ' + result.mediumRiskCount + ' customers\n';
        message += '• Low Risk: ' + result.lowRiskCount + ' customers\n\n';
        
        if (!result.customerDetails.isEmpty()) {
            message += 'Top High-Risk Customers:\n';
            for (ChurnRiskCalculator.CustomerRiskDetail detail : result.customerDetails) {
                if (detail.riskLevel == 'High') {
                    message += '• ' + detail.accountName + ': ' + detail.riskScore + '% risk\n';
                }
            }
        }
        return message;
    }
    
    private static String formatCustomerDetailMessage(ChurnRiskAnalyzer.CustomerDetailResult detail) {
        String message = 'Customer: ' + detail.customer.accountName + '\n';
        message += 'Risk Level: ' + detail.customer.riskLevel + ' (' + detail.customer.riskScore + '%)\n\n';
        message += 'Risk Factors:\n';
        if (detail.customer.riskFactors != null && !detail.customer.riskFactors.isEmpty()) {
            for (String factor : detail.customer.riskFactors) {
                message += '• ' + factor + '\n';
            }
        } else {
            message += '• No significant risk factors identified\n';
        }
        return message;
    }
    
    private static String formatReasonsMessage(ChurnRiskCalculator.CustomerRiskDetail customer) {
        String message = 'Why ' + customer.accountName + ' is at ' + customer.riskLevel + ' risk:\n\n';
        if (customer.riskFactors != null && !customer.riskFactors.isEmpty()) {
            for (String factor : customer.riskFactors) {
                message += '• ' + factor + '\n';
            }
        } else {
            message += 'No specific risk factors identified.\n';
        }
        return message;
    }
    
    private static String formatTopRisksMessage(ChurnRiskAnalyzer.TopRisksResult result) {
        String message = 'Top ' + result.customers.size() + ' High-Risk Customers:\n\n';
        Integer rank = 1;
        for (ChurnRiskCalculator.CustomerRiskDetail customer : result.customers) {
            message += rank + '. ' + customer.accountName + ': ' + customer.riskScore + '% (' + customer.riskLevel + ')\n';
            rank++;
        }
        return message;
    }
    
    private static String formatTrendMessage(ChurnRiskAnalyzer.TrendResult trend) {
        String message = 'Churn Trend (' + trend.months + ' months):\n';
        message += 'Trend Direction: ' + trend.trendDirection + '\n';
        if (trend.trendChange != 0) {
            message += 'Change: ' + (trend.trendChange > 0 ? '+' : '') + trend.trendChange + '%\n\n';
        }
        message += 'Monthly Data:\n';
        for (ChurnRiskAnalyzer.TrendDataPoint point : trend.dataPoints) {
            message += '• ' + point.monthLabel + ': ' + point.averageRiskScore + '% avg risk, ' + point.highRiskCount + ' high-risk customers\n';
        }
        return message;
    }
    
    private static String formatPredictionMessage(ChurnRiskAnalyzer.PredictionResult prediction) {
        String message = 'Prediction for next ' + prediction.predictionDays + ' days:\n\n';
        message += 'Current Risk: ' + prediction.currentRiskScore + '%\n';
        message += 'Predicted Risk: ' + prediction.predictedRiskScore + '% (' + prediction.predictedRiskLevel + ')\n';
        message += 'Confidence: ' + prediction.confidence + '%\n';
        return message;
    }
    
    private static String formatSegmentMessage(ChurnRiskAnalyzer.SegmentResult segment) {
        String message = 'Churn Risk for ' + segment.segmentField + ': ' + segment.segmentValue + '\n\n';
        message += 'Average Risk Score: ' + segment.averageRiskScore + '%\n';
        message += 'Total Customers: ' + segment.totalCustomers + '\n';
        message += 'High Risk: ' + segment.highRiskCount + '\n';
        message += 'Medium Risk: ' + segment.mediumRiskCount + '\n';
        message += 'Low Risk: ' + segment.lowRiskCount + '\n';
        return message;
    }
    
    private static String formatComparisonMessage(ChurnRiskAnalyzer.ComparisonResult comparison) {
        String message = 'Churn Risk Comparison:\n\n';
        message += comparison.period1Label + ':\n';
        message += '  Average Risk: ' + comparison.period1.averageRisk + '%\n';
        message += '  High Risk Count: ' + comparison.period1.highRiskCount + '\n\n';
        message += comparison.period2Label + ':\n';
        message += '  Average Risk: ' + comparison.period2.averageRisk + '%\n';
        message += '  High Risk Count: ' + comparison.period2.highRiskCount + '\n\n';
        message += 'Change: ' + (comparison.change > 0 ? '+' : '') + comparison.change + '% (' + 
                   (comparison.changePercent > 0 ? '+' : '') + comparison.changePercent + '%)\n';
        return message;
    }
    
    private static String formatActionsMessage(List<ChurnRiskAnalyzer.ActionSuggestion> suggestions, String customerName) {
        String message = 'Action Suggestions for ' + customerName + ':\n\n';
        if (suggestions.isEmpty()) {
            message += 'No specific actions recommended at this time.\n';
        } else {
            Integer index = 1;
            for (ChurnRiskAnalyzer.ActionSuggestion suggestion : suggestions) {
                message += index + '. ' + suggestion.title + ' (' + suggestion.priority + ')\n';
                message += '   ' + suggestion.description + '\n';
                if (String.isNotBlank(suggestion.template)) {
                    message += '   Template: ' + suggestion.template + '\n';
                }
                message += '\n';
                index++;
            }
        }
        return message;
    }
    
    /**
     * Format utilization message
     */
    private static String formatUtilizationMessage(TeamUtilizationCalculator.UtilizationResult result) {
        String message = 'Team Salesforce Utilization Analysis:\n\n';
        message += 'Overall Utilization Score: ' + result.overallUtilizationScore + '% (' + result.overallUtilizationLevel + ')\n';
        message += 'Average ROI Score: ' + result.averageROI + '%\n';
        message += 'Total Users Analyzed: ' + result.totalUsers + '\n\n';
        message += 'Risk Distribution:\n';
        message += '• High Risk (needs attention): ' + result.highRiskCount + '\n';
        message += '• Medium Risk: ' + result.mediumRiskCount + '\n';
        message += '• Low Risk (good utilization): ' + result.lowRiskCount + '\n\n';
        
        if (result.userDetails != null && !result.userDetails.isEmpty()) {
            message += 'Top Users Needing Attention:\n';
            Integer rank = 1;
            for (TeamUtilizationCalculator.UserUtilizationDetail detail : result.userDetails) {
                if (detail.needsTraining) {
                    message += rank + '. ' + detail.userName + ' (' + detail.userEmail + ')\n';
                    message += '   Utilization: ' + detail.utilizationScore + '% (' + detail.utilizationLevel + ')\n';
                    message += '   ROI Score: ' + detail.roiScore + '%\n';
                    if (detail.riskFactors != null && !detail.riskFactors.isEmpty()) {
                        message += '   Issues: ' + String.join(detail.riskFactors, ', ') + '\n';
                    }
                    message += '\n';
                    rank++;
                }
            }
        }
        
        return message;
    }
    
    /**
     * Format training needs message
     */
    private static String formatTrainingNeedsMessage(
        List<TeamUtilizationCalculator.UserUtilizationDetail> needsTraining,
        TeamUtilizationCalculator.UtilizationResult result
    ) {
        String message = 'Users Needing Training:\n\n';
        
        if (needsTraining.isEmpty()) {
            message += '✅ Great news! No users currently need training based on utilization metrics.\n';
            message += 'Your team is utilizing Salesforce effectively.';
        } else {
            message += 'Found ' + needsTraining.size() + ' users who may benefit from additional training:\n\n';
            Integer rank = 1;
            for (TeamUtilizationCalculator.UserUtilizationDetail detail : needsTraining) {
                message += rank + '. ' + detail.userName + ' (' + detail.userEmail + ')\n';
                message += '   Utilization Score: ' + detail.utilizationScore + '% (' + detail.utilizationLevel + ')\n';
                message += '   ROI Score: ' + detail.roiScore + '%\n';
                if (detail.riskFactors != null && !detail.riskFactors.isEmpty()) {
                    message += '   Issues:\n';
                    for (String factor : detail.riskFactors) {
                        message += '   • ' + factor + '\n';
                    }
                }
                message += '\n';
                rank++;
            }
            message += 'Recommendation: Schedule Salesforce training sessions to improve utilization and ROI.';
        }
        
        return message;
    }
    
    /**
     * Generate test data (for setup/testing)
     */
    @AuraEnabled
    public static String generateTestData() {
        try {
            TeamUtilizationDataGenerator.generateTestData();
            return 'Test data generated successfully! Created utilization metrics for active users.';
        } catch (Exception e) {
            return 'Error generating test data: ' + e.getMessage();
        }
    }
    
    /**
     * Generate low login activity test data (for testing underutilization scenarios)
     */
    @AuraEnabled
    public static String generateLowLoginActivityTestData() {
        try {
            TeamUtilizationDataGenerator.generateLowActivityTestData();
            return 'Low login activity test data generated successfully! Created metrics for users with declining login activity.';
        } catch (Exception e) {
            return 'Error generating low login activity test data: ' + e.getMessage();
        }
    }
    
    /**
     * Response wrapper class
     */
    public class AgentResponse {
        @AuraEnabled public String type { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public Object data { get; set; }
    }
}
