public with sharing class RollUpSummary {
    
    public static void rollup(Map<Id,sObject> triggerNewMap, Map<Id,sObject> triggerOldMap, Boolean isDelete){
        Map<Id,sObject> triggerMap = new Map<Id,sObject>(isDelete ? triggerOldMap : triggerNewMap);
        Set<String> parentObjIds = new Set<String>();
        System.debug('****parentObjIds  => '+parentObjIds);
        

        Map<String,List<Roll_Up_Summary_Settings__c>> mapRecord = new Map<String,List<Roll_Up_Summary_Settings__c>>();
        Id objId = isDelete ? triggerOldMap.values()[0].Id : triggerNewMap.values()[0].Id;
            string objName = String.valueOf(objId.getSObjectType());

            List<Roll_Up_Summary_Settings__c> rollSett = [SELECT Name, Active__c, OperationType__c, SourceObject__c, SourceField__c, TargetObject__c,TargetField__c,
                                                                TargetObjectRelationField__c,FilterCriteria__c
                                                                FROM Roll_Up_Summary_Settings__c 
                                                                WHERE SourceObject__c =: objName ];
            if(rollSett.size() >0){
                for(Roll_Up_Summary_Settings__c roll:rollSett){
                    if(!mapRecord.keySet().contains(roll.TargetObject__c)){
                        mapRecord.put(roll.TargetObject__c,new List<Roll_Up_Summary_Settings__c>());
                    }
                    mapRecord.get(roll.TargetObject__c).add(roll);                    
                }

            }
            System.debug('*****mapRecord size '+mapRecord.keyset().size() + ' mapRecord ==> '+mapRecord);
            if(!mapRecord.isEmpty()){
                for(String pObj : mapRecord.keySet()){
                    if(rollSett.size() > 0){
                        for(sObject obj : triggerMap.values()){
                            parentObjIds.add((String)obj.get(rollSett[0].TargetObjectRelationField__c));
                        }

                    //Id highPriorityJobId = Database.executeBatch(new RollUpSummaryParentBatch(parentObjIds,mapRecord.get(pObj)), 200);
                    /*if(!Test.isRunningTest()){
                        Boolean jobMovedToFrontOfQueue = FlexQueue.moveJobToFront(highPriorityJobId);
                    }*/
                }
            }


    }
}
}