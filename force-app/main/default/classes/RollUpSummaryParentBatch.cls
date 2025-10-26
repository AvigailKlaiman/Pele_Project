public with sharing class RollUpSummaryParentBatch implements Database.Batchable<sObject>,Database.Stateful{

    String objName;
    String trgetObjRelationField;
    List<Roll_Up_Summary_Settings__c> rollUpSumSettList = new List<Roll_Up_Summary_Settings__c>();

    public RollUpSummaryParentBatch(String objName) {
        this.objName = objName;
        this.rollUpSumSettList = [SELECT Name, Active__c, OperationType__c, SourceObject__c, SourceField__c, TargetObject__c,TargetField__c, TargetObjectRelationField__c,FilterCriteria__c
                                                               FROM Roll_Up_Summary_Settings__c 
                                                               WHERE SourceObject__c =: objName];
        if(!rollUpSumSettList.isEmpty()){
            this.trgetObjRelationField = rollUpSumSettList[0].TargetObjectRelationField__c;
        }
                                                               
    }


    public Database.QueryLocator start(Database.BatchableContext BC){

        DateTime dayAgo = System.now().addDays(-1);
        String queryStr = 'SELECT Id, ' + trgetObjRelationField  + ' FROM ' + objName + ' WHERE LastModifiedDate >=: dayAgo';
    
        return Database.getQueryLocator(queryStr);
    
    }
    
    public void execute(Database.BatchableContext BC, List<sObject> sObjectList){
        System.debug('@#$#@sObjectList: ' + sObjectList.size());
        Set<String> partentObjIds;
        List<Roll_Up_Summary_Settings__c> rollUpSettList;
        Set<String> parentObjIds = new Set<String>();
        Map<String,List<Roll_Up_Summary_Settings__c>> mapRecord = new Map<String,List<Roll_Up_Summary_Settings__c>>();
        Map<Id,sObject> triggerMap = new Map<Id,sObject>();

        // List<Roll_Up_Summary_Settings__c> rollUpSumSettList = [SELECT Name, Active__c, OperationType__c, SourceObject__c, SourceField__c, TargetObject__c,TargetField__c, TargetObjectRelationField__c,FilterCriteria__c
        //                                                        FROM Roll_Up_Summary_Settings__c 
        //                                                        WHERE SourceObject__c =: objName];
    
        for(sObject sObj : sObjectList){
            triggerMap.put(sObj.Id, sObj);
            System.debug('@#$#@sObject: ' + sObj);

        }

        for(Roll_Up_Summary_Settings__c roll : rollUpSumSettList){
            if(!mapRecord.keySet().contains(roll.TargetObject__c)){
                mapRecord.put(roll.TargetObject__c,new List<Roll_Up_Summary_Settings__c>());
            }
            mapRecord.get(roll.TargetObject__c).add(roll);                    
        }
		

		System.debug('*****mapRecord size '+mapRecord.keyset().size() + ' mapRecord ==> '+mapRecord);
		if(!mapRecord.isEmpty()){
			for(String pObj : mapRecord.keySet()){
				if(rollUpSumSettList.size() > 0){
					for(sObject obj : triggerMap.values()){
						parentObjIds.add((String)obj.get(rollUpSumSettList[0].TargetObjectRelationField__c));
					}
                    fetchAndUpdateData(mapRecord.get(pObj), parentObjIds);
				//Id highPriorityJobId = Database.executeBatch(new RollUpSummaryParentBatch(parentObjIds,mapRecord.get(pObj)), 200);
				}
			}
		}

    }
    
    public void finish(Database.BatchableContext bc){
        
    }

    public void fetchAndUpdateData(List<Roll_Up_Summary_Settings__c> rollUpSettList, Set<String> parentObjIds){
        String parentObjName;
        String parentObjectField;
        Set<String> targetFields = new Set<String>();
        String QUERY = 'SELECT Id';

        Map<String,List<Roll_Up_Summary_Settings__c>> RollUpSettPerFilterMap = new Map<String,List<Roll_Up_Summary_Settings__c>>();
        for(Roll_Up_Summary_Settings__c sett : rollUpSettList){
            QUERY += ', '+sett.TargetField__c;
            if(!RollUpSettPerFilterMap.containsKey(sett.FilterCriteria__c)){
                RollUpSettPerFilterMap.put(sett.FilterCriteria__c,new List<Roll_Up_Summary_Settings__c>());
            } 
            RollUpSettPerFilterMap.get(sett.FilterCriteria__c).add(sett);
            targetFields.add(sett.TargetField__c);
            parentObjName = sett.TargetObject__c;
            parentObjectField = sett.TargetObjectRelationField__c;
        }
        QUERY += ' FROM '+parentObjName + ' WHERE Id IN: parentObjIds';
        
        System.debug('*** QUERY Parent ==> '+QUERY);

        List<Sobject> scope = Database.query(QUERY);
        updateData(scope, RollUpSettPerFilterMap, parentObjectField, targetFields, parentObjIds);
    }

    public void updateData(List<Sobject> scope, Map<String,List<Roll_Up_Summary_Settings__c>> RollUpSettPerFilterMap, String parentObjectField, Set<String> targetFields, Set<String> parentObjIds){
        
        String SourceObject;
        List<sObject> parentObjToUpdate = new List<sObject>();
        Map<Id,List<AggregateResult>> lstAggregateResultOfTargerObject = new Map<Id,List<AggregateResult>>();
        System.debug('*** RollUpSettPerFilterMap ==> '+RollUpSettPerFilterMap);
        for(String settKey:RollUpSettPerFilterMap.keySet()){
            String queryStr ='SELECT '+parentObjectField;
            for(Roll_Up_Summary_Settings__c settRecordDetaild: RollUpSettPerFilterMap.get(settKey)){
                queryStr+=', '+settRecordDetaild.OperationType__c+'('+settRecordDetaild.SourceField__c+')'+settRecordDetaild.TargetField__c;
                SourceObject = settRecordDetaild.SourceObject__c;
            }
            queryStr += ' FROM '+SourceObject;
            if(settKey != null){
                queryStr +=  ' WHERE '+parentObjectField +' IN: parentObjIds AND '+settKey;
            }
            queryStr+= ' GROUP BY '+parentObjectField;
            System.debug('*** query ==> '+queryStr);
            List<AggregateResult> aggregR = Database.query(queryStr);
            System.debug('*** aggregR ==> '+aggregR);
            if(aggregR.size()>0){
                for(AggregateResult reslt:aggregR){
                    if(!lstAggregateResultOfTargerObject.containsKey((String)reslt.get(parentObjectField))){
                        lstAggregateResultOfTargerObject.put((String)reslt.get(parentObjectField),new List<AggregateResult>());
                    }
                    lstAggregateResultOfTargerObject.get((String)reslt.get(parentObjectField)).add(reslt);
                } 
            }
        }
        System.debug('*** lstAggregateResultOfTargerObject ==> '+lstAggregateResultOfTargerObject);
        Set<String> updatedFields;
        for(sObject parentObj:scope){
            updatedFields = new Set<String>();
            System.debug('*** parentObj ==> '+parentObj);
            for( AggregateResult aggregatRslt : lstAggregateResultOfTargerObject.get(parentObj.Id)){
                System.debug('*** aggregatRslt ==> '+aggregatRslt);
                for(String targerFieldName:targetFields){
                    System.debug('*** targerFieldName ==> '+targerFieldName);
                    String str = String.ValueOf(aggregatRslt);
                    if(str.contains(targerFieldName)){
                        parentObj.put(targerFieldName,aggregatRslt.get(targerFieldName));
                        updatedFields.add(targerFieldName);        
                    }else if(!updatedFields.contains(targerFieldName)){
                        parentObj.put(targerFieldName,0);
                    }
    
                }
            }
            parentObjToUpdate.add(parentObj);
        }
        System.debug('*** parentObjToUpdate ==> '+parentObjToUpdate);
        Database.SaveResult [] updateResult = Database.update(parentObjToUpdate, false);
        for (Database.SaveResult r : updateResult)  {
            if (!r.isSuccess()) {
                for (Database.Error e : r.getErrors()) {
                    //to update the record with the error massage
                } 
            }
        }       
    }


}