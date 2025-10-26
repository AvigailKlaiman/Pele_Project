@isTest
public with sharing class UserTriggerTest {

    @TestSetup
    static void setup(){
        
        UserRole userrole = [SELECT Id, DeveloperName FROM UserRole WHERE DeveloperName = 'Hanam_Manager' LIMIT 1];
        User adminUser = [SELECT Id, UserRoleId FROM User WHERE Profile.Name='System Administrator' LIMIT 1];
        adminUser.UserRoleId = userRole.Id;
        adminUser.IsActive = true;        
        update adminUser;
        
        Account acct = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc', 'Test', '234545676');
        System.runAs(adminUser) {
            insert acct;
        }
    }

    @isTest
    static void updateContactTest(){
        User adminUser = [SELECT Id, UserRoleId FROM User WHERE Profile.Name='System Administrator' AND IsActive = true LIMIT 1];

        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact cont = TestDataFactory.createContact(acc.Id, '854698521');
        cont.Portal_User__c = false;
        insert cont;

        Id profileId = [SELECT Id FROM Profile WHERE Name='Custom Community User' LIMIT 1].Id;
        String nick = 'testNewNickname';
        User newUser = new User(                    
            Email = cont.Email, 
            EmailEncodingKey = 'UTF-8', 
            FirstName = cont.FirstName, 
            LastName = cont.LastName, 
            Alias = (cont.FirstName.substring(0, 1)+cont.LastName).length() > 8 ? (cont.FirstName.substring(0, 1)+cont.LastName).substring(0, 8) : (cont.FirstName.substring(0, 1)+cont.LastName),
            LanguageLocaleKey = 'iw', 
            LocaleSidKey = 'iw_IL', 
            ContactId = cont.Id, 
            TimeZoneSidKey = 'Asia/Jerusalem', 
            Username = cont.Email+'pele--dev', 
            CommunityNickname = nick, 
            ProfileId = profileId, 
            IsActive = false);
        insert newUser;

        newUser.IsActive = true;

        Test.startTest();
        System.runAs(adminUser){
            update newUser;
        }
        Test.stopTest();
    }
}