@isTest
public with sharing class DeactivatePortalUserTest {

    @TestSetup
    static void setup(){
        
        UserRole userrole = [SELECT Id, DeveloperName FROM UserRole WHERE DeveloperName = 'Hanam_Manager' LIMIT 1];
        User adminUser = [SELECT Id, UserRoleId FROM User WHERE Profile.Name='System Administrator' LIMIT 1];
        adminUser.UserRoleId = userRole.Id;
        adminUser.IsActive = true;        
        update adminUser;
        
        Account acct = TestDataFactory.createBusinessAccount('Supplier', 'TestAcc', 'Test', '333444556');
        System.runAs(adminUser) {
            insert acct;
        }
    }
    
    @isTest
    static void activatePortalUserEventTest(){
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Contact cont = TestDataFactory.createContact(acc.Id, '854698521');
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
            IsActive = true);
        insert newUser;

        List<DeactivatePortalUser__e> usersToActivate = new List<DeactivatePortalUser__e>();
        usersToActivate.add(new DeactivatePortalUser__e(UserId__c= newUser.id, isActivate__c = false));
        List<Database.SaveResult> results = EventBus.publish(usersToActivate);

        Test.startTest();
            List<User> uNew = [SELECT Id, IsActive FROM User WHERE CommunityNickname = 'testNewNickname'];          
        Test.stopTest();
        System.assertEquals(false, !uNew[0].IsActive);
    }
}