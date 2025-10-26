public with sharing class AccountTriggerHelper {

    public static final String TRiGGER_CLASS_NAME =  'AccountTriggerHelper';
    public static Map<String, Schema.RecordTypeInfo> accRTMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();


    public static void MakeAccountAsPartner(List<Account> newAccountList){
        System.debug('###AccountTriggerHelper###');
        List<Account> accountListToUpdate = new List<Account>();
        try{
            for (Account acc : newAccountList) {
                if(acc.RecordTypeId == accRTMap.get('Supplier').getRecordTypeId()){
                    accountListToUpdate.add(new Account(Id = acc.Id, IsPartner = true));
                }
            }
            if(accountListToUpdate.size() > 0){
                update accountListToUpdate;
            }
        }
        catch(Exception exp) {
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        }
    }

    public static void createQueue(List<Account> newAccountList, Map<Id, Account> oldAccountMap){
        System.debug('****here createQueue ==>');
        Set<String> accountNameSet = new Set<String>();
        Map<String,Account> accountPrimaryOwnerMap = new Map<String,Account>();
        
        for(Account newAcc : newAccountList){
            // insert || update was null newAcc != null
            if(newAcc.CreateQueue__c && !oldAccountMap.get(newAcc.Id).CreateQueue__c){
                string accId=newAcc.id;
                accountNameSet.add(accId.substring(0,accId.length()-3) +' משתמש של שותף');
                accountPrimaryOwnerMap.put(newAcc.Id,newAcc);
            }
        }
        System.debug('****accountNameSet ==> ' + accountNameSet);
        if(!accountNameSet.isEmpty()){
          createGroupQueue(accountNameSet,newAccountList,accountPrimaryOwnerMap);
        }
    }

    public static void createGroupQueue(Set<String> accountNameSet, List<Account> newAccountList, Map<String,Account> accountPrimaryOwnerMap){

        Set<String> developerNameSet = new Set<String>();
        Map<String,String> developerNameGroupIdMap = new Map<String,String>();
        List<Id> newGroupIdsLst = new List<Id>();
        Map<String,Group> groupIdByNameMap = new Map<String,Group>();
        Map<String,String> developerNameMap = new Map<String,String>();
        List<Group> groupToInsert = new List<Group>();
        List<GroupMember> groupMemberToInsert = new List<GroupMember>();
        List<QueueSobject> sobjectQueueToInsert = new List<QueueSobject>();

        List<String> queuesObjectList = System.Label.ObjectNameForQueues.split(',');
        //{'Case','Contract__c','Data_Integrity_Summary__c','LP__c','Meter__c','Meter_History__c','Monthly_Debit_LP_VS_SR__c','SR__c','Supplier_In_Settlement__c','Monthly_Summarized_Balance__c'};
        
        if(!accountNameSet.isEmpty()){
            List<UserRole> UserRoleList = [ SELECT Id, Name, PortalType, DeveloperName 
                                            FROM UserRole 
                                            WHERE PortalType = 'Partner' AND Name IN: accountNameSet ];
            if(!UserRoleList.isEmpty()){
                for(UserRole usrRol : UserRoleList){
                    developerNameSet.add(usrRol.DeveloperName);
                    developerNameMap.put(usrRol.DeveloperName,usrRol.Name);
                }
            }
            System.debug('***developerNameSet => '+developerNameSet);
            System.debug('***developerNameMap => '+developerNameMap);
            List<Group> groupList = [SELECT Id, Name, DeveloperName, Type 
                                    FROM Group
                                    WHERE (Type = 'Queue' OR Type = 'Role') AND DeveloperName IN: developerNameSet];
            if(!groupList.isEmpty()){
                for(Group grp : groupList){
                    System.debug('***grp => '+grp);
                    developerNameGroupIdMap.put(developerNameMap.get(grp.DeveloperName),grp.Id);
                }
            }
            System.debug('****developerNameGroupIdMap => '+developerNameGroupIdMap);
            Map<String,String> newGroupNameToAccountMap = new Map<String,String>();
            Map<Id,String> accountIdToGroupNameMap = new Map<Id,String>();
            /* -------Create Queue-------- */
            for(Account newAcc : accountPrimaryOwnerMap.values()){
                Integer count = 0;
                // String groupName = 'Supplier'+count++;
                String groupName = 'Supplier'+count;
                 string accId=newAcc.id;
                 accId = accId.substring(0,accId.length()-3);
                // if(newAcc.Name.length() > 40){
                //     groupName = newAcc.Name.substring(0, 40);
                // }else{
                //     groupName = newAcc.Name;
                // }

                newGroupNameToAccountMap.put(groupName,accId);
                accountIdToGroupNameMap.put(newAcc.Id,groupName);

                Group newGroup = new Group(Name = groupName, Type = 'Queue');
                groupToInsert.add(newGroup);
            }
            Database.SaveResult[] srList = Database.insert(groupToInsert, false);
            for(Integer i=0; i< accountPrimaryOwnerMap.size(); i++){
                if(srList[i].isSuccess()){
                    System.debug('***srList[i] ==> '+srList[i]);
                    System.debug('***groupToInsert[i] ==> '+groupToInsert[i]);
                }
            }
            for (Database.SaveResult sr : srList) {
                if(sr.isSuccess()) {
                    newGroupIdsLst.add(sr.getId());
                }else{
                    System.debug('***sr.error => '+sr.getErrors());
                }
            }
            if(!newGroupIdsLst.isEmpty()){
                Map<Id,Group> newGroupMap = new Map<Id,Group>([SELECT Id, Name, DeveloperName, Type 
                                                                FROM Group
                                                                WHERE Id In: newGroupIdsLst]);
                if(newGroupMap != null){
                    for(Group newGrp : newGroupMap.values() ){
                        System.debug('****newGrp ==> '+newGrp);
                        groupIdByNameMap.put(newGrp.Name,newGrp);
                        //String groupIdForGM = developerNameGroupIdMap.get(newGrp.DeveloperName);
                        GroupMember newMember = new GroupMember(GroupId=newGrp.Id, UserOrGroupId = developerNameGroupIdMap.get(newGroupNameToAccountMap.get(newGrp.Name)+' משתמש של שותף')); 
                        groupMemberToInsert.add(newMember);
                        for(String objectName : queuesObjectList){
                            QueueSobject sobjectQueue = new QueueSobject(SobjectType = objectName, QueueId = newGrp.Id);
                            sobjectQueueToInsert.add(sobjectQueue);
                        }
                    }
                    System.debug('****groupIdByNameMap ==> '+groupIdByNameMap);
                    for(Account newAcc : newAccountList){
                        if(accountPrimaryOwnerMap.containsKey(newAcc.Id)){
                            newAcc.SupplierQueueId__c  = groupIdByNameMap.get(accountIdToGroupNameMap.get(newAcc.Id))?.Id;
                            newAcc.Supplier_Queue_Name__c = groupIdByNameMap.get(accountIdToGroupNameMap.get(newAcc.Id))?.DeveloperName;
                        }
                    }
                    ID jobID = System.enqueueJob(new CreateGroupMember_Queue(groupMemberToInsert,sobjectQueueToInsert));
                }
            }
        }
    }

}