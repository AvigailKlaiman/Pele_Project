public with sharing class AddContactTable_LWC_Ctrl {

    @AuraEnabled
    public static List<String> checkIfContactsExistsByEmail(List<String> emailsList){
        System.debug('emailsList : ' + emailsList);
        List<String> foundContacts = new List<String>();
        for(Contact con : [SELECT Id, Email FROM Contact WHERE Email IN :emailsList]){
            //Protect agains empty strings query
            if (con.Email != null && con.Email != ''){
                foundContacts.add(con.Email);
            }
        }
        System.debug('foundContacts : ' + foundContacts.size());
        return foundContacts.size()>0 ? foundContacts : null;
    }

    @AuraEnabled
    public static List<String> checkIfContactsExistsByAccNum(List<String> contNumList){
        List<String> foundContacts = new List<String>();
        for(Contact con : [SELECT Id, ID__c FROM Contact WHERE ID__c IN :contNumList]){
            //Protect agains empty strings query
            if (con.ID__c != null && con.ID__c != ''){
                foundContacts.add(con.ID__c);
            }
        }
        System.debug('foundContacts : ' + foundContacts.size());
        return foundContacts.size()>0 ? foundContacts : null;
    }


    @AuraEnabled
    public static Map<String, String> getPickListValues(String object_name, String field_name) {
        Map<String, String> values = new Map<String, String>{};
        String[] types = new String[]{object_name};
        Schema.DescribeSobjectResult[] results = Schema.describeSObjects(types);
        for(Schema.DescribeSobjectResult res : results) {
            for (Schema.PicklistEntry entry : res.fields.getMap().get(field_name).getDescribe().getPicklistValues()) {
                if (entry.isActive()) {values.put(entry.getValue(), entry.getLabel());}
            }
        }
        return values;
    }

    @AuraEnabled
    public static String createCustomers(Id accId, String customersList){
        List<Contact> contactsToInsert = new List<Contact>();
        List<Object> contactsList = (List<Object>) JSON.deserializeUntyped(customersList);
        String uRoleId = '';
        uRoleId = UserInfo.getUserRoleId();
        UserLicense userLic = [SELECT Id, TotalLicenses, UsedLicenses FROM UserLicense WHERE Name= 'Partner Community' AND Status = 'Active'];
        Boolean isFreeLicense = userLic != null ? userLic.TotalLicenses - userLic.UsedLicenses > 0 ? true : false : true;      
        System.debug('####isFreeLicense : ' + isFreeLicense);

        for(Object cont : contactsList){
            Map<String, Object> contact = (Map<String, Object>) cont;
            Boolean isPortalUser = Boolean.valueOf(contact.get('PortalUser'));
            System.debug('####isPortalUser : ' + isPortalUser);
            if(!isFreeLicense && !Test.isRunningTest() && isPortalUser){
                return System.Label.NoLicense;
            }else if((uRoleId == '' || uRoleId== null) && !Test.isRunningTest() && isPortalUser){
                return System.Label.NoRole;
            }else{                
                contactsToInsert.add(new Contact (AccountId = accId,
                                                TypeID__c = String.valueOf(contact.get('IDType')), 
                                                ID__c = String.valueOf(contact.get('IDNum')), 
                                                Email = String.valueOf(contact.get('Email')), 
                                                FirstName = String.valueOf(contact.get('FirstName')), 
                                                LastName = String.valueOf(contact.get('LastName')), 
                                                Phone = String.valueOf(contact.get('Phone')), 
                                                MobilePhone = String.valueOf(contact.get('MobilePhone')), 
                                                Fax = String.valueOf(contact.get('Fax')), 
                                                Role__c = String.valueOf(contact.get('Role')), 
                                                Contact_Role__c = String.valueOf(contact.get('Role')), 
                                                Mailing_Approved__c = Boolean.valueOf(contact.get('MailinApproved')), 
                                                Portal_User__c = isPortalUser));
                System.debug('contact: '+contact);
            }
        }
      

        if(contactsToInsert.size() > 0){
            try{
                String errStr = '';
                Database.SaveResult[] srList;
                srList = Database.insert(contactsToInsert, false);           
                // Iterate through each returned result
                for (Database.SaveResult sr : srList) {
                    if (!sr.isSuccess()) {
                        for(Database.Error err : sr.getErrors()) {
                            System.debug('The following error has occurred.');                    
                            System.debug(err.getStatusCode() + ': ' + err.getMessage());
                            System.debug('Contact fields that affected this error: ' + err.getFields());
                            errStr = errStr == '' ? err.getMessage() : errStr + '\n' + err.getMessage();
                        }
                    }
                }
                if(errStr != ''){
                    return errStr;
                }
                //Utils_Global_Functions.dmlOnObjectList(contactsToInsert, 'Contact', 'insert');
                return 'SUCCESS';
            } catch (Exception e) {
                return e.getMessage();
            }            
        } else {
            return 'No contacts Found';
        }   
    } 


}