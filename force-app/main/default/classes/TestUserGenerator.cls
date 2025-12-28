/**
 * Test User Generator
 * Creates test users for testing the Salesforce Adoption Agent
 */
public with sharing class TestUserGenerator {
    
    /**
     * Generate test users (up to 10 total)
     * Creates users with Standard User profile
     * Handles license limit gracefully
     */
    public static void generateTestUsers() {
        // Get Standard User profile
        Profile standardProfile = [
            SELECT Id, Name 
            FROM Profile 
            WHERE Name = 'Standard User' 
            LIMIT 1
        ];
        
        if (standardProfile == null) {
            throw new CalloutException('Standard User profile not found. Please ensure you have a Standard User profile.');
        }
        
        // Check how many active users already exist
        Integer existingUserCount = [
            SELECT COUNT() 
            FROM User 
            WHERE IsActive = true 
            AND ProfileId = :standardProfile.Id
        ];
        
        // Try to create up to 5 users (to avoid license limits)
        Integer maxUsersToCreate = 5;
        Integer usersToCreate = Math.min(maxUsersToCreate, 10 - existingUserCount);
        
        if (usersToCreate <= 0) {
            System.debug('Already have ' + existingUserCount + ' active users. No need to create more.');
            return;
        }
        
        // Get org ID for email domain
        Organization org = [SELECT Id, InstanceName FROM Organization LIMIT 1];
        String orgId = String.valueOf(org.Id).substring(0, 15);
        String emailDomain = 'test' + orgId + '@example.com';
        
        // Create users one at a time to handle license limits gracefully
        List<User> newUsers = new List<User>();
        Integer createdCount = 0;
        
        for (Integer i = 1; i <= usersToCreate; i++) {
            String username = 'testuser' + orgId + i + '@test.com';
            String email = 'testuser' + i + emailDomain;
            String lastName = 'Test User ' + i;
            String alias = 'tuser' + i;
            if (alias.length() > 8) {
                alias = alias.substring(0, 8);
            }
            
            User newUser = new User(
                FirstName = 'Test',
                LastName = lastName,
                Email = email,
                Username = username,
                Alias = alias,
                ProfileId = standardProfile.Id,
                TimeZoneSidKey = 'America/New_York',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                IsActive = true
            );
            newUsers.add(newUser);
        }
        
        // Try to insert users, handle license limit error
        try {
            insert newUsers;
            createdCount = newUsers.size();
            System.debug('Created ' + createdCount + ' test users.');
        } catch (DmlException e) {
            if (e.getMessage().contains('LICENSE_LIMIT_EXCEEDED')) {
                // Try creating just one user
                if (newUsers.size() > 1) {
                    try {
                        List<User> singleUser = new List<User>{ newUsers[0] };
                        insert singleUser;
                        createdCount = 1;
                        System.debug('Created 1 test user (license limit reached).');
                    } catch (DmlException e2) {
                        throw new CalloutException('License limit exceeded. Cannot create more users. ' +
                            'You currently have ' + existingUserCount + ' active users. ' +
                            'Please free up licenses or use existing users for testing.');
                    }
                } else {
                    throw new CalloutException('License limit exceeded. Cannot create more users. ' +
                        'You currently have ' + existingUserCount + ' active users. ' +
                        'Please free up licenses or use existing users for testing.');
                }
            } else {
                throw e;
            }
        }
        
        System.debug('Total active users: ' + (existingUserCount + createdCount));
    }
    
    /**
     * Generate a specific number of test users
     */
    public static void generateTestUsers(Integer count) {
        if (count <= 0 || count > 50) {
            throw new CalloutException('Count must be between 1 and 50.');
        }
        
        // Get Standard User profile
        Profile standardProfile = [
            SELECT Id, Name 
            FROM Profile 
            WHERE Name = 'Standard User' 
            LIMIT 1
        ];
        
        if (standardProfile == null) {
            throw new CalloutException('Standard User profile not found.');
        }
        
        // Get org ID for email domain
        Organization org = [SELECT Id, InstanceName FROM Organization LIMIT 1];
        String orgId = String.valueOf(org.Id).substring(0, 15);
        String emailDomain = 'test' + orgId + '@example.com';
        
        // Create users
        List<User> newUsers = new List<User>();
        Integer existingCount = [
            SELECT COUNT() 
            FROM User 
            WHERE IsActive = true 
            AND ProfileId = :standardProfile.Id
            AND Username LIKE '%testuser%'
        ];
        
        for (Integer i = existingCount + 1; i <= existingCount + count; i++) {
            String username = 'testuser' + orgId + i + '@test.com';
            String email = 'testuser' + i + emailDomain;
            String lastName = 'Test User ' + i;
            String alias = 'tuser' + i;
            if (alias.length() > 8) {
                alias = alias.substring(0, 8);
            }
            
            User newUser = new User(
                FirstName = 'Test',
                LastName = lastName,
                Email = email,
                Username = username,
                Alias = alias,
                ProfileId = standardProfile.Id,
                TimeZoneSidKey = 'America/New_York',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                IsActive = true
            );
            newUsers.add(newUser);
        }
        
        // Insert users
        insert newUsers;
        
        System.debug('Created ' + newUsers.size() + ' test users.');
    }
}

