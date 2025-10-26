public without sharing class ContactTriggerHelper {

    public static final String TRiGGER_CLASS_NAME =  'ContactTriggerHelper';

    public static Map<String, Schema.RecordTypeInfo> contactRTMap = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();

    public static void CreatePortalUser(List<Contact> newContactList, Map<Id, Contact> oldContactMap){
        String uRoleId = '';
        uRoleId = UserInfo.getUserRoleId();
        UserLicense userLic = [SELECT Id, TotalLicenses, UsedLicenses FROM UserLicense WHERE Name= 'Partner Community' AND Status = 'Active'];
        Boolean isFreeLicense = userLic != null ? userLic.TotalLicenses - userLic.UsedLicenses > 0 ? true : false : true;

        System.debug('isFreeLicense : ' + isFreeLicense);
        System.debug('uRoleId : ' + uRoleId);
        List<Contact> portalContactsToCreate = new List<Contact>();
        List<Contact> portalContactsToDeactivate = new List<Contact>();
        Map<Id, Id> contactUserMap = new Map<Id, Id>();
        Set<Id> contactIds = new Set<Id>();

        try{
            for(Contact cont : newContactList){
                System.debug('###### portaluser: '+cont.Portal_User__c);          
                if(cont.RecordTypeId == contactRTMap.get('SupplierContact').getRecordTypeId() && oldContactMap != null){
                    if(cont.Portal_User__c != oldContactMap.get(cont.Id).Portal_User__c && cont.Portal_User__c == true){
                        if(!isFreeLicense && !Test.isRunningTest()){
                            cont.Portal_User__c.addError(System.Label.NoLicense);
                        }else if((uRoleId == '' || uRoleId== null) && !Test.isRunningTest()){
                            cont.Portal_User__c.addError(System.Label.NoRole);
                        }else{
                            portalContactsToCreate.add(cont);
                            contactIds.add(cont.Id);
                        }                    
                    }else if (cont.Portal_User__c != oldContactMap.get(cont.Id).Portal_User__c && cont.Portal_User__c == false){
                        portalContactsToDeactivate.add(cont);
                        contactIds.add(cont.Id);
                    }  
                    
                } else if (cont.RecordTypeId == contactRTMap.get('SupplierContact').getRecordTypeId() && oldContactMap == null && cont.Portal_User__c == true){
                    if(!isFreeLicense && !Test.isRunningTest()){
                        cont.Portal_User__c.addError(System.Label.NoLicense);
                    }else if((uRoleId == '' || uRoleId== null) && !Test.isRunningTest()){
                        cont.Portal_User__c.addError(System.Label.NoRole);
                    }else{
                        portalContactsToCreate.add(cont);
                        contactIds.add(cont.Id);
                    }                
                }
            }

            for(User us : [SELECT Id, ContactId FROM User WHERE ContactId IN: contactIds]){
                contactUserMap.put(us.ContactId, us.Id);
            }
            if(portalContactsToCreate.size() > 0){
                createUser(portalContactsToCreate, contactUserMap);
            }
            if(portalContactsToDeactivate.size() > 0){
                deactivateUser(portalContactsToDeactivate, contactUserMap);
            }
        }
        catch(Exception exp) {
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        }        
    }

    private static void createUser(List<Contact> contList, Map<Id, Id> contactUserMap){
        System.debug('###### contList: '+contList);
        Id profileId = [SELECT Id FROM Profile WHERE Name='Custom Community User' LIMIT 1].Id;
        ENV__c env = ENV__c.getInstance();
        List<User> usersToCreate = new List<User>();
        List<DeactivatePortalUser__e> usersToActivate = new List<DeactivatePortalUser__e>();

        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.EmailHeader.triggerUserEmail = false;       
        dmo.EmailHeader.triggerOtherEmail = false;
        dmo.EmailHeader.triggerAutoResponseEmail = false;       
        dmo.optAllOrNone = false;

        for(Contact con : contList){
            if(contactUserMap.keySet().contains(con.Id)){
                System.debug('###### isActivate__c = true: ');
                usersToActivate.add(new DeactivatePortalUser__e(UserId__c= contactUserMap.get(con.Id), isActivate__c = true));
            } else {
                // create portal user
                String nick = con.email != null ? con.email.substring(0, con.email.indexOf('@')) : '';
                nick += Datetime.now().getTime();
                User newUser = new User(                    
                    Email = con.Email, 
                    EmailEncodingKey = 'UTF-8', 
                    FirstName = con.FirstName, 
                    LastName = con.LastName, 
                    Alias = (con.FirstName.substring(0, 1)+con.LastName).length() > 8 ? (con.FirstName.substring(0, 1)+con.LastName).substring(0, 8) : (con.FirstName.substring(0, 1)+con.LastName),
                    LanguageLocaleKey = 'iw', 
                    LocaleSidKey = 'iw_IL', 
                    ContactId = con.Id, 
                    TimeZoneSidKey = 'Asia/Jerusalem', 
                    Username = env.Env_value__c != 'PROD' ? con.Email+'pele--'+env.Env_value__c : con.Email+'--pelep',
                    CommunityNickname = nick, 
                    ProfileId = profileId, 
                    IsActive = true,
                    FederationIdentifier = con.Noga_Username__c);
                newUser.setOptions(dmo);
                usersToCreate.add(newUser);                   
            }     
        }

        if(usersToCreate.size() > 0){
            System.debug('###### usersToCreate: '+usersToCreate);
            Utils_Global_Functions.dmlOnObjectListWithLog(usersToCreate, 'User', 'insert', TRiGGER_CLASS_NAME, 'Trigger');
        } else if (usersToActivate.size() > 0){
            System.debug('### usersToActivate: '+usersToActivate); 
            publishEvent(usersToActivate);
        }        
    }

    private static void deactivateUser(List<Contact> contList, Map<Id, Id> contactUserMap){
        List<DeactivatePortalUser__e> usersToDeactivate = new List<DeactivatePortalUser__e>();
        for(Contact con : contList){
            if(contactUserMap.keySet().contains(con.Id)){
                usersToDeactivate.add(new DeactivatePortalUser__e(UserId__c= contactUserMap.get(con.Id), isActivate__c = false));
            }
        }
        if(usersToDeactivate.size() > 0){
            System.debug('### usersToDeactivate: '+usersToDeactivate); 
            publishEvent(usersToDeactivate);
        }
    }
	@testVisible
    private static void publishEvent(List<DeactivatePortalUser__e> eventList){
        // Call method to publish events
        List<Database.SaveResult> results = EventBus.publish(eventList);
        // Inspect publishing result for each event
        for (Database.SaveResult sr : results) {
            if (sr.isSuccess()) {
                System.debug('Successfully published event.');
            } else {
                for(Database.Error err : sr.getErrors()) {
                    System.debug('Error returned: ' +
                                err.getStatusCode() +
                                ' - ' +
                                err.getMessage());
                }
            }       
        }
    }

    /** 
        * ────────────────────────────────────────────────────────────────────────────┐ 
        * Method that checks the Is_Update_For_Gefen_Flag checkbox when one of the 
        * fields is updated
        * 
        * ─────────────────────────────────────────────────────────────────────────── 
        * @author           Andrei Trakhtenberg   <atrakhtenberg@deloitte.co.il> 
        * @created          03-02-2021    
        * ────────────────────────────────────────────────────────────────────────────┘ 
    */ 

    //Not In Use If not used until 1.1.2024 delete
   /* public static void updateForGefenFlag(Map<Id, Contact> newContactMap, Map<Id, Contact> oldContactMap){

        List<String> changedFildsList = new List<String>{'ID__c', 'Role__c', 'Mailing_Approved__c', 'TypeID__c', 'Portal_User__c', 'Email_Address__c', 
                                                         'Email', 'MailingAddress', 'MobilePhone', 'OtherAddress', 'OtherPhone', 'Phone', 'AccountId'};
        try{                                                 
            for(Contact newCont : newContactMap.values()){
                Contact oldCont = oldContactMap.get(newCont.Id);
                for(String field : changedFildsList){
                    if(newCont.get(field) != oldCont.get(field)){
                        newCont.Is_Update_For_Gefen_Flag__c = true;
                    }
                }
            } 
        } catch(Exception exp) {
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        }   
    }*/
}