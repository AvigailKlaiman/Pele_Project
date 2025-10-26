global with sharing class RollUpSummaryChildBatch implements Database.Batchable<sObject>, Database.Stateful {
    public String QUERY;
    //public String PobjectName;
    //public String CobjectName;
    global String TargetObjectRelationField;
    public Set<String> partentObjId;
    public List<Roll_Up_Summary_Settings__c> rollUpSettList = new List<Roll_Up_Summary_Settings__c>();

    global RollUpSummaryChildBatch(String query,List<Roll_Up_Summary_Settings__c> rollUpSettList){
        //this.PobjectName = pObject;
        //this.CobjectName = cObject;
        partentObjId = new Set<String>(); 
        this.QUERY = query;
        this.rollUpSettList = rollUpSettList;/*[SELECT SourceObject__c,SourceField__c,TargetObject__c,TargetField__c,
                                                                TargetObjectRelationField__c,OperationField__c,FilterCriteria__c
                                                                FROM Roll_Up_Summary_Settings__c
                                                                WHERE SourceObject__c =: CobjectName AND
                                                                TargetObject__c =: PobjectName];*/
                                                                
        this.TargetObjectRelationField = rollUpSettList[0].TargetObjectRelationField__c;
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        /*String whereClause = ' WHERE ';
        Boolean isWhereClause = false;
        
        if(rollUpSettList.size() > 0){/
            for(Roll_Up_Summary_Settings__c sett:rollUpSettList){
                if(sett.SourceField__c != 'Id'){
                    QUERY += sett.SourceField__c+', ';
                }
                if(sett.FilterCriteria__c != null){
                    isWhereClause = true;
                    if(whereClause != ' WHERE '){
                        whereClause += ' OR';
                    }
                    whereClause += sett.FilterCriteria__c;
                }
            }
        }
        QUERY += TargetObjectRelationField;
        QUERY += ' FROM '+rollUpSettList[0].SourceObject__c;
        System.debug('****whereClause : '+whereClause);
        QUERY += isWhereClause ? whereClause : '';

        System.debug('****QUERY : '+QUERY);*/
        return Database.getQueryLocator(QUERY);

    }

    global void execute(Database.BatchableContext BC,List<Sobject> scope){
        
        System.debug('*** scope ==> '+scope);
        System.debug('*** TargetObjectRelationField ==> '+TargetObjectRelationField);
        for(SObject obj: scope){
            if((string)obj.get(TargetObjectRelationField) != null){
                this.partentObjId.add((String)obj.get(TargetObjectRelationField));
            }           
        }

        System.debug('**** parentObjId '+this.partentObjId);
    }

    global void finish(Database.BatchableContext bc){
        System.debug('**** parentObjId '+this.partentObjId);
        RollUpSummaryParentBatch myBatchObject = new RollUpSummaryParentBatch(this.partentObjId,this.rollUpSettList); 
        Database.executeBatch(myBatchObject,200);
    }
}