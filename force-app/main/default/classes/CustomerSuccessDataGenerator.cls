/**
 * Customer Success Data Generator
 * Creates realistic test data with real company names for Customer Success Agent testing
 */
public with sharing class CustomerSuccessDataGenerator {
    
    // Realistic company names by industry
    private static final Map<String, List<String>> COMPANY_NAMES = new Map<String, List<String>>{
        'Technology' => new List<String>{
            'Acme Software Solutions', 'TechNova Systems', 'CloudVantage Inc', 'DataStream Technologies',
            'InnovateTech Corp', 'SmartCode Solutions', 'NextGen Applications', 'PixelPerfect Software',
            'CodeCraft Industries', 'Digital Dynamics LLC', 'AgileWorks Systems', 'CyberSphere Technologies'
        },
        'Healthcare' => new List<String>{
            'MedCare Associates', 'HealthFirst Systems', 'PatientCare Solutions', 'WellnessTech Medical',
            'MediData Services', 'CareStream Health', 'HealthTech Innovations', 'VitalSign Systems'
        },
        'Finance' => new List<String>{
            'Financial Partners Group', 'SecureBank Solutions', 'WealthManagement Pro', 'FinanceFlow Systems',
            'TrustFund Advisors', 'CapitalEdge Financial', 'MoneyWise Services', 'InvestSmart Technologies'
        },
        'Manufacturing' => new List<String>{
            'Industrial Manufacturing Co', 'Precision Parts Inc', 'AutoManufacturing Group', 'MetalWorks Industries',
            'QualityProduction LLC', 'FactoryFlow Systems', 'ManufacturingTech Solutions'
        },
        'Retail' => new List<String>{
            'RetailMax Stores', 'ShopSmart Enterprises', 'ConsumerDirect Corp', 'MarketPlace Solutions',
            'RetailTech Innovations', 'StoreFront Systems', 'CommerceHub Retail'
        },
        'Education' => new List<String>{
            'EduTech Solutions', 'Learning Management Systems', 'CampusConnect Technologies', 'StudySmart Platforms',
            'AcademicSoft Services', 'EduFlow Systems'
        },
        'Telecommunications' => new List<String>{
            'ConnectTel Services', 'NetComm Solutions', 'TelecomGlobal Systems', 'WirelessNet Technologies',
            'BroadbandConnect Inc', 'SignalFlow Communications'
        },
        'Energy' => new List<String>{
            'EnergySource Solutions', 'PowerGrid Systems', 'RenewableEnergy Corp', 'EcoPower Technologies',
            'EnergyFlow Services', 'SustainablePower Systems'
        }
    };
    
    public static void generateTestData() {
        // Create Accounts with realistic names
        List<Account> accounts = createAccounts();
        insert accounts;
        
        // Create Customer Success Metrics with realistic patterns
        List<CustomerSuccessMetric__c> metrics = createCustomerMetrics(accounts);
        insert metrics;
        
        // Create Cases (support tickets) with realistic scenarios
        List<Case> cases = createCases(accounts);
        insert cases;
        
        // Create Opportunities (engagement history)
        List<Opportunity> opportunities = createOpportunities(accounts);
        insert opportunities;
    }
    
    /**
     * Generate test data specifically for testing low login activity scenarios
     * Creates accounts with very low sales team login activity to test underutilization alerts
     */
    public static void generateLowLoginActivityTestData() {
        List<Account> accounts = new List<Account>();
        List<String> industries = new List<String>(COMPANY_NAMES.keySet());
        
        // Create 10 accounts with very low login activity patterns
        for (Integer i = 0; i < 10; i++) {
            String industry = industries[Math.mod(i, industries.size())];
            List<String> companyNames = COMPANY_NAMES.get(industry);
            String companyName = 'Low Activity ' + companyNames[Math.mod(i, companyNames.size())];
            
            Decimal revenue = 1000000 + (Math.random() * 4000000); // $1M - $5M
            
            Account acc = new Account(
                Name = companyName,
                Industry = industry,
                AnnualRevenue = revenue,
                Customer_Tier__c = i < 3 ? 'Enterprise' : (i < 7 ? 'Mid-Market' : 'SMB'),
                BillingCity = getRandomCity(),
                BillingState = getRandomState(),
                BillingCountry = 'United States'
            );
            accounts.add(acc);
        }
        
        insert accounts;
        
        // Create metrics with very low and declining login activity
        List<CustomerSuccessMetric__c> metrics = new List<CustomerSuccessMetric__c>();
        
        for (Integer accIndex = 0; accIndex < accounts.size(); accIndex++) {
            Account acc = accounts[accIndex];
            
            // Create 6 months of data showing declining login activity
            for (Integer month = 0; month < 6; month++) {
                // Different patterns of low activity:
                // First 3: Very low from start, getting worse
                // Next 3: Moderate start, sharp decline
                // Last 4: Recent sharp drop
                
                Decimal baseLoginCount;
                Decimal baseEngagement;
                
                if (accIndex < 3) {
                    // Very low activity from the start, declining further
                    baseLoginCount = 150 - (month * 20); // Drops from 150 to 30
                    baseEngagement = 40 - (month * 5); // Drops from 40 to 10
                } else if (accIndex < 6) {
                    // Moderate start, sharp recent decline
                    if (month < 3) {
                        baseLoginCount = 400 - (month * 30); // Was 400, 370, 340
                        baseEngagement = 60 - (month * 3);
                    } else {
                        // Sharp drop in last 3 months
                        baseLoginCount = 250 - ((month - 3) * 60); // Drops to 70
                        baseEngagement = 51 - ((month - 3) * 10); // Drops to 21
                    }
                } else {
                    // Recent sharp drop (was good, now bad)
                    if (month < 2) {
                        baseLoginCount = 600 - (month * 20); // Was 600, 580
                        baseEngagement = 75 - (month * 2);
                    } else {
                        // Sharp drop in last 4 months
                        baseLoginCount = 560 - ((month - 2) * 120); // Drops to 80
                        baseEngagement = 73 - ((month - 2) * 15); // Drops to 13
                    }
                }
                
                // Add some variance but keep it realistic
                Decimal loginCount = Math.max(10, baseLoginCount + (Math.random() * 30) - 15);
                Decimal engagement = Math.max(5, Math.min(100, baseEngagement + (Math.random() * 8) - 4));
                
                CustomerSuccessMetric__c metric = new CustomerSuccessMetric__c(
                    Account__c = acc.Id,
                    Metric_Date__c = Date.today().addMonths(-month).toStartOfMonth(),
                    Login_Count__c = Math.max(0, loginCount),
                    Active_Users__c = Math.floor(Math.random() * 15) + 5, // Low active users
                    Feature_Usage_Score__c = Math.floor(Math.random() * 20) + engagement - 10,
                    Engagement_Score__c = engagement,
                    NPS_Score__c = Math.floor(Math.random() * 5) + 2 // Low NPS
                );
                metrics.add(metric);
            }
        }
        
        insert metrics;
        
        // Create some unresolved cases for these low-activity accounts
        List<Case> cases = new List<Case>();
        List<String> statuses = new List<String>{'New', 'In Progress', 'Escalated', 'Waiting for Customer'};
        List<String> caseSubjects = new List<String>{
            'Salesforce Training Needed', 'User Adoption Issues', 'Login Problems', 
            'Feature Not Being Used', 'Team Not Engaging', 'Low Utilization Concerns'
        };
        
        for (Integer accIndex = 0; accIndex < accounts.size(); accIndex++) {
            Account acc = accounts[accIndex];
            // Low activity accounts have more support cases about adoption
            Integer caseCount = 2 + Integer.valueOf(Math.floor(Math.random() * 4)); // 2-5 cases
            
            for (Integer i = 0; i < caseCount; i++) {
                Case c = new Case(
                    AccountId = acc.Id,
                    Subject = caseSubjects[Integer.valueOf(Math.floor(Math.random() * caseSubjects.size()))],
                    Status = statuses[Integer.valueOf(Math.floor(Math.random() * statuses.size()))],
                    Priority = 'High',
                    Description = 'Sales team showing low Salesforce utilization. ' + acc.Name + ' needs adoption support.'
                );
                cases.add(c);
            }
        }
        
        insert cases;
    }
    
    private static List<Account> createAccounts() {
        List<Account> accounts = new List<Account>();
        Integer nameIndex = 0;
        
        // Create 25 realistic accounts with varied risk profiles
        List<String> industries = new List<String>(COMPANY_NAMES.keySet());
        
        for (Integer i = 0; i < 25; i++) {
            String industry = industries[Math.mod(i, industries.size())];
            List<String> companyNames = COMPANY_NAMES.get(industry);
            String companyName = companyNames[Math.mod(nameIndex, companyNames.size())];
            nameIndex++;
            
            // Vary revenue and tier based on index
            Decimal revenue = 500000 + (Math.random() * 4500000); // $500K - $5M
            String tier = getTierByIndex(i);
            
            Account acc = new Account(
                Name = companyName,
                Industry = industry,
                AnnualRevenue = revenue,
                Customer_Tier__c = tier,
                BillingCity = getRandomCity(),
                BillingState = getRandomState(),
                BillingCountry = 'United States'
            );
            accounts.add(acc);
        }
        
        return accounts;
    }
    
    private static List<CustomerSuccessMetric__c> createCustomerMetrics(List<Account> accounts) {
        List<CustomerSuccessMetric__c> metrics = new List<CustomerSuccessMetric__c>();
        
        for (Integer accIndex = 0; accIndex < accounts.size(); accIndex++) {
            Account acc = accounts[accIndex];
            
            // Create metrics for last 6 months to show trends
            for (Integer month = 0; month < 6; month++) {
                // Determine risk profile based on account index
                Boolean isHighRisk = (accIndex < 8); // First 8 accounts = high risk
                Boolean isMediumRisk = (accIndex >= 8 && accIndex < 17); // Next 9 = medium risk
                
                Decimal baseLoginCount = 600;
                Decimal baseEngagement = 75;
                
                if (isHighRisk) {
                    // High risk: declining logins over time
                    baseLoginCount = 700 - (month * 80); // Drops from 700 to 220
                    baseEngagement = 75 - (month * 8); // Drops from 75 to 27
                } else if (isMediumRisk) {
                    // Medium risk: slight decline
                    baseLoginCount = 550 - (month * 30); // Drops from 550 to 400
                    baseEngagement = 70 - (month * 4); // Drops from 70 to 50
                } else {
                    // Low risk: stable or slight increase
                    baseLoginCount = 500 + (month * 10); // Increases from 500 to 550
                    baseEngagement = 75 + (month * 2); // Increases from 75 to 85
                }
                
                // Add some variance
                Decimal loginCount = baseLoginCount + (Math.random() * 50) - 25;
                Decimal engagement = baseEngagement + (Math.random() * 10) - 5;
                
                CustomerSuccessMetric__c metric = new CustomerSuccessMetric__c(
                    Account__c = acc.Id,
                    Metric_Date__c = Date.today().addMonths(-month).toStartOfMonth(),
                    Login_Count__c = Math.max(0, loginCount),
                    Active_Users__c = Math.floor(Math.random() * 40) + 15,
                    Feature_Usage_Score__c = Math.floor(Math.random() * 30) + engagement - 20,
                    Engagement_Score__c = Math.max(0, Math.min(100, engagement)),
                    NPS_Score__c = Math.floor(Math.random() * 7) + 4
                );
                metrics.add(metric);
            }
        }
        
        return metrics;
    }
    
    private static List<Case> createCases(List<Account> accounts) {
        List<Case> cases = new List<Case>();
        List<String> statuses = new List<String>{'New', 'In Progress', 'Escalated', 'Waiting for Customer', 'Closed'};
        List<String> priorities = new List<String>{'Low', 'Medium', 'High', 'Critical'};
        List<String> caseSubjects = new List<String>{
            'Login Issues', 'Feature Request', 'Performance Problem', 'Billing Question',
            'Integration Support', 'Data Export Request', 'User Access Issue', 'Dashboard Not Loading',
            'API Error', 'Customization Help', 'Training Request', 'Bug Report'
        };
        
        for (Integer accIndex = 0; accIndex < accounts.size(); accIndex++) {
            Account acc = accounts[accIndex];
            
            // High risk accounts get more unresolved tickets
            Integer caseCount;
            if (accIndex < 8) {
                caseCount = 4 + Integer.valueOf(Math.floor(Math.random() * 4)); // 4-7 cases
            } else if (accIndex < 17) {
                caseCount = 2 + Integer.valueOf(Math.floor(Math.random() * 3)); // 2-4 cases
            } else {
                caseCount = Integer.valueOf(Math.floor(Math.random() * 3)); // 0-2 cases
            }
            
            for (Integer i = 0; i < caseCount; i++) {
                String status = statuses[Integer.valueOf(Math.floor(Math.random() * statuses.size()))];
                // High risk accounts have more unresolved cases
                if (accIndex < 8 && i < 4) {
                    status = statuses[Integer.valueOf(Math.floor(Math.random() * 4))]; // Exclude 'Closed'
                }
                
                Case c = new Case(
                    AccountId = acc.Id,
                    Subject = caseSubjects[Integer.valueOf(Math.floor(Math.random() * caseSubjects.size()))],
                    Status = status,
                    Priority = priorities[Integer.valueOf(Math.floor(Math.random() * priorities.size()))],
                    Description = 'Support case for ' + acc.Name
                );
                cases.add(c);
            }
        }
        
        return cases;
    }
    
    private static List<Opportunity> createOpportunities(List<Account> accounts) {
        List<Opportunity> opportunities = new List<Opportunity>();
        List<String> stages = new List<String>{'Qualification', 'Needs Analysis', 'Value Proposition', 'Id. Decision Makers', 'Perception Analysis', 'Proposal/Price Quote', 'Negotiation/Review', 'Closed Won', 'Closed Lost'};
        
        for (Account acc : accounts) {
            // Create 1-4 opportunities per account
            Integer oppCount = 1 + Integer.valueOf(Math.floor(Math.random() * 4));
            
            for (Integer i = 0; i < oppCount; i++) {
                String stage = stages[Integer.valueOf(Math.floor(Math.random() * stages.size()))];
                
                Opportunity opp = new Opportunity(
                    AccountId = acc.Id,
                    Name = 'Expansion Opportunity ' + (i + 1) + ' - ' + acc.Name,
                    StageName = stage,
                    Amount = Math.floor(Math.random() * 150000) + 20000,
                    CloseDate = Date.today().addDays(Integer.valueOf(Math.floor(Math.random() * 180))),
                    Probability = getProbabilityByStage(stage),
                    Type = 'New Business'
                );
                opportunities.add(opp);
            }
        }
        
        return opportunities;
    }
    
    private static String getTierByIndex(Integer index) {
        if (index < 8) return 'Enterprise';
        if (index < 17) return 'Mid-Market';
        return 'SMB';
    }
    
    private static Integer getProbabilityByStage(String stage) {
        Map<String, Integer> probabilities = new Map<String, Integer>{
            'Qualification' => 10,
            'Needs Analysis' => 20,
            'Value Proposition' => 30,
            'Id. Decision Makers' => 40,
            'Perception Analysis' => 50,
            'Proposal/Price Quote' => 60,
            'Negotiation/Review' => 75,
            'Closed Won' => 100,
            'Closed Lost' => 0
        };
        return probabilities.get(stage) != null ? probabilities.get(stage) : 50;
    }
    
    private static String getRandomCity() {
        List<String> cities = new List<String>{
            'San Francisco', 'New York', 'Chicago', 'Los Angeles', 'Boston', 'Seattle',
            'Austin', 'Denver', 'Atlanta', 'Dallas', 'Miami', 'Phoenix', 'Portland', 'San Diego'
        };
        return cities[Integer.valueOf(Math.floor(Math.random() * cities.size()))];
    }
    
    private static String getRandomState() {
        List<String> states = new List<String>{
            'CA', 'NY', 'TX', 'FL', 'IL', 'WA', 'MA', 'CO', 'GA', 'NC', 'VA', 'AZ', 'OR'
        };
        return states[Integer.valueOf(Math.floor(Math.random() * states.size()))];
    }
}
