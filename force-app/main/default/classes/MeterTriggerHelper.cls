/*
Task: R-02721
Last Modified By: Avigail Klaiman
Last Modified Date: 05/05/2025
Created By: Gal Tzukerberg
*/
public with sharing class MeterTriggerHelper {

    public static final String TRiGGER_CLASS_NAME =  'MeterTriggerHelper';

  /*  public static void assignSupplierInSettlementToMeter(List<Meter__c> newMeterList){
        Set<Id> contractIds = new Set<Id>();
        for(Meter__c newMeter : newMeterList){
            contractIds.add(newMeter.Customer_Contract__c);
        }
        Map<Id,Contract__c> contractMap =  new Map<Id,Contract__c>([SELECT Customer__c,Supplier_License__c,Last_Mobility_Date__c
                                            FROM Contract__c 
                                            WHERE Id IN: contractIds]);

        if(!contractMap.isEmpty()){
            for(Meter__c newMeter: newMeterList){
                Contract__c contractByMeter = contractMap.get(newMeter.Customer_Contract__c);
                if( contractByMeter.Customer__c != null || contractByMeter.Supplier_License__c != null || contractByMeter.Last_Mobility_Date__c != null){
                    newMeter.End_Customer__c = contractByMeter.Customer__c;
                    newMeter.Supplier_in_Settlement__c = contractByMeter.Supplier_License__c;
                    newMeter.Meter_Last_Mobility_Date__c = contractByMeter.Last_Mobility_Date__c;
                }
            }
        }
    }*/

    public static void createMeterHistory(List<Meter__c> newList, Map<Id, Meter__c> oldMap){

        Set<Id> newMeterIds = new Set<Id>();
        Set<Id> oldMeterIds = new Set<Id>();
        Set<Id> contractIds = new Set<Id>();
        Set<String> fieldsToCheck = new Set<String>();
        String contrFieldsSet = '';
        Map<String, String> meterFieldsMapping = new Map<String, String>();
        Map<String, String> contractFieldsMapping = new Map<String, String>();
        Map<Id, Contract__c> contractMap = new Map<Id, Contract__c>();
        List<Meter__c> newMeter = new List<Meter__c>();
        List<Meter_Historical_Tracking__c> meterHistToInsert = new List<Meter_Historical_Tracking__c>();
        List<Meter_Historical_Tracking__c> meterHistToUpdate = new List<Meter_Historical_Tracking__c>();
        Set<String> supplierIDBNSet = new Set<String>();
        Map<Id,String> accountIDQueueMap = new Map<Id,String>();

        for(Historical_Tracking__mdt meterTrack : [SELECT Id, Object_API__c, API_Field__c, Check_if_IsChanged__c, For_History_Record__c, 
                                                        Meter_Historical_Tracking_Field__c 
                                                   FROM Historical_Tracking__mdt]){
            if(meterTrack.Check_if_IsChanged__c && meterTrack.Object_API__c == 'Meter__c'){
                fieldsToCheck.add(meterTrack.API_Field__c);
            }

            if(meterTrack.For_History_Record__c && meterTrack.Object_API__c == 'Meter__c'){         
                meterFieldsMapping.put(meterTrack.API_Field__c, meterTrack.Meter_Historical_Tracking_Field__c);
            } else if (meterTrack.For_History_Record__c && meterTrack.Object_API__c == 'Contract__c'){
                contractFieldsMapping.put(meterTrack.API_Field__c, meterTrack.Meter_Historical_Tracking_Field__c);
                contrFieldsSet = contrFieldsSet == '' ? meterTrack.API_Field__c + ',' : contrFieldsSet + meterTrack.API_Field__c + ',';
            }               
        }
        contrFieldsSet = contrFieldsSet.removeEnd(',');
        System.debug('********contrFieldsSet: '+contrFieldsSet);
        System.debug('********meterFieldsMapping: '+meterFieldsMapping);
        for(Meter__c meter : newList){
            supplierIDBNSet.add(meter.Supplier_ID_BN__c);
            Boolean isChanged = false;
            Boolean isNew = false;
            try{
                for(String fildName : fieldsToCheck){
                    if(oldMap != null && oldMap.containsKey(meter.Id) && meter.get(fildName) != oldMap.get(meter.Id).get(fildName)){
                        isChanged = true;
                    } else if (oldMap == null){
                        isChanged = true;
                        isNew = true;
                    }
                }
            } catch(Exception exp){
                Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
            }
            contractIds.add(meter.Customer_Contract__c);
            if(isChanged && isNew){
                newMeterIds.add(meter.Id);
            } else if(isChanged){                
                oldMeterIds.add(meter.Id);              
            }
        }
        System.debug('********accountIDQueueMap: '+accountIDQueueMap);
        //get queues 
        for(Account acc : [SELECT Id, SupplierQueueId__c FROM Account WHERE ID_BN__c IN :supplierIDBNSet]){
            accountIDQueueMap.put(acc.Id, acc.SupplierQueueId__c);
        }
        System.debug('********accountIDQueueMap: '+accountIDQueueMap);
        String query = 'SELECT ' + contrFieldsSet + ' FROM Contract__c WHERE Id IN: contractIds';
        System.debug('********query: '+query);
        List<Contract__c> contrList = Database.query(query);
        for(Contract__c contr : contrList){
            contractMap.put(contr.Id, contr);
        }

        if(newMeterIds.size() > 0){//CREATE METER HISTORY            
            for(Meter__c meter : newList){
                if(newMeterIds.contains(meter.Id) && (meter.HistoricalDistributor__c == System.Label.ID_IECIL || meter.HistoricalDistributor__c == null)){ 
                    Meter_Historical_Tracking__c newMetHistTrack = createHistTrackToInsert(meter, meterFieldsMapping, contractFieldsMapping, contractMap, 
                                                                                            'Create', null, 1,accountIDQueueMap);
                    System.debug('###newMetHistTrack==> ' + newMetHistTrack);
                    if(newMetHistTrack != null){
                        meterHistToInsert.add(newMetHistTrack);
                    }
                }                             
            }
        }

        System.debug('@@@@@@Old Meter Ids: ' + oldMeterIds);
        if(oldMeterIds.size() > 0){//GET THE LATEST METER HISTORY            
            Map<Id, Id> histTrackMap = new Map<Id, Id>();
            Map<Id, Decimal> histTrackNumMap = new Map<Id, Decimal>();
            for(Meter_Historical_Tracking__c mht : [SELECT Id, Historical_Tracking_Numerator__c, Meter__c
                                                    FROM Meter_Historical_Tracking__c 
                                                    WHERE Meter__c IN: oldMeterIds 
                                                    AND Valid_Until__c = null
                                                    ORDER BY Historical_Tracking_Numerator__c DESC]){
                if(!histTrackNumMap.containsKey(mht.Meter__c)){
                    histTrackNumMap.put(mht.Meter__c, mht.Historical_Tracking_Numerator__c);
                    histTrackMap.put(mht.Meter__c, mht.Id);
                    meterHistToUpdate.add(new Meter_Historical_Tracking__c (Id = mht.Id, Valid_Until__c = datetime.now()));
                }                                
            }
            System.debug('###histTrackNumMap==> ' + histTrackNumMap);
            System.debug('###histTrackMap==> ' + histTrackMap);        
            for(Meter__c meter : newList){//CREATE NEW METER HISTORY AND UPDATE OLD METER HISTORY
                if(oldMeterIds.contains(meter.Id) && (meter.HistoricalDistributor__c == System.Label.ID_IECIL || meter.HistoricalDistributor__c == null)){                
                    System.debug('###Meter ID: ' + meter.Id);
                    System.debug('#####histTrackMap: ' + histTrackMap);
                    System.debug('#######histTrackNumMap: ' + histTrackNumMap);
                    Meter_Historical_Tracking__c newMetHistTrack = createHistTrackToInsert(meter, meterFieldsMapping, contractFieldsMapping, contractMap, 
                                                                                        'Update', histTrackMap.get(meter.Id), histTrackNumMap.get(meter.Id) != null ? histTrackNumMap.get(meter.Id) + 1 : 1,accountIDQueueMap);
                    if(newMetHistTrack != null){
                        meterHistToInsert.add(newMetHistTrack);
                    }                                      
                }
            }
        }

        System.debug('###meterHistToInsert==> ' + meterHistToInsert);
        System.debug('###meterHistToUpdate==> ' + meterHistToUpdate);
        if(meterHistToInsert.size() > 0){
            Utils_Global_Functions.dmlOnObjectListWithLog(meterHistToInsert, 'Meter_Historical_Tracking__c', 'insert', TRiGGER_CLASS_NAME, 'Trigger');
        }
        if(meterHistToUpdate.size() > 0){
            Utils_Global_Functions.dmlOnObjectListWithLog(meterHistToUpdate, 'Meter_Historical_Tracking__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
        }
    }

    private static Meter_Historical_Tracking__c createHistTrackToInsert(Meter__c meter, Map<String, String> meterFieldsMapping, Map<String, String> contractFieldsMapping, 
                                                                    Map<Id, Contract__c> contractMap, String type, Id prevRec, Decimal numerator,Map<Id,String> accountIDQueueMap){
        Meter_Historical_Tracking__c newMetHistTrack = new Meter_Historical_Tracking__c();        
        try{
            for(String meterField : meterFieldsMapping.keySet()){
                newMetHistTrack.put(meterFieldsMapping.get(meterField), meter.get(meterField));
            }
            for(String contrField : contractFieldsMapping.keySet()){
                newMetHistTrack.put(contractFieldsMapping.get(contrField), contractMap.get(meter.Customer_Contract__c ).get(contrField));
            }
        } catch(Exception exp){
            Utils_Global_Functions.insertLogTrigger( exp.getMessage() + '\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME );
        }
        newMetHistTrack.Historical_Tracking_Numerator__c = numerator;
        newMetHistTrack.Valid_From__c = datetime.now();
        newMetHistTrack.Edit_Type__c = type;
        System.debug('accountIDQueueMap.get(meter.Supplier__c) '+accountIDQueueMap.get(meter.Supplier__c));
        if(accountIDQueueMap.get(meter.Supplier__c)==null){
           newMetHistTrack.OwnerId = Label.PELE_Automation_ID;
        }
        else{
            newMetHistTrack.OwnerId = accountIDQueueMap.get(meter.Supplier__c);
        }                                                               	
        if(type == 'Update'){
            newMetHistTrack.Previous_Record__c = prevRec;
        }
        System.debug('********newMetHistTrack to insert: '+newMetHistTrack);
        return newMetHistTrack;
    }

    public static void createNewMeterHistory(List<Meter__c> newMeterList, Map<Id, Meter__c> oldMap){
        // List & Map Set
        Map<String,Meters_Features_and_Mobility_History__mdt> ChangeFieldsMobilityToMDTMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
        Map<String,Meters_Features_and_Mobility_History__mdt> ChangeFieldsFeatureToMDTMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
        Map<String,Meters_Features_and_Mobility_History__mdt> mappingFieldsMobilityMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
        Map<String,String> mappingFieldsFeatureMap = new Map<String,String>();
        //Map<String,List<Meters_Features_and_Mobility_History__mdt>> featureMdtMap2 = new Map<String,List<Meters_Features_and_Mobility_History__mdt>>();
        Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>> featureMdtMap = new Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>>();
        List<Meters_Features_and_Mobility_History__mdt> featureMdtRecordsLst = new List<Meters_Features_and_Mobility_History__mdt>();
        Map<String,Meter_Mobility_History__c> meterMobilityToInsertMap = new Map<String,Meter_Mobility_History__c>();
        List<Meter_Feature_History__c> newMeterFeatureLst = new List<Meter_Feature_History__c>();
        Set<String> featureNameToCreateSet = new Set<String>();
        Set<Id> contractIdsSet = new Set<Id>();
        Map<Id,Contract__c> contractMap;
    
        // varibials
        Meters_Features_and_Mobility_History__mdt meterHistoryMDT;
        Supplier_in_Settlement__c supplierSett;
        String rangeType;
        String contractFields = '';
        Boolean isInsert;
        String featureDuplicate;

        for(Meter__c newMetr: newMeterList){
            contractIdsSet.add(newMetr.Customer_Contract__c);
        }
        
        Supplier_in_Settlement__c supplierInSettlementIEC = MeterFeatureMobilityHistory.getSupplierInSettelmentDetails();

        // get meter changes by meter history meta data
        List<Meters_Features_and_Mobility_History__mdt> meterHistoryMDTLst = [  SELECT Meter_Feature_History__c,Meter_Mobility_History__c, Meter_Mobility_History_Field_API__c ,
                                                                                    Check_if_IsChanged__c, Field_API__c, Approved_Mobility__c, Meter_Feature_History_Feature_Name__c,
                                                                                    Mobility__c, Meter_Feature_History_API_Field__c, Ongoing__c, Start_Date_Type__c , Object_API__c,
                                                                                    Is_End_Date__c , Is_SA__c, Is_Not_Start_Date__c
                                                                                FROM Meters_Features_and_Mobility_History__mdt];
        for(Meters_Features_and_Mobility_History__mdt meterMDT : meterHistoryMDTLst){
            if(meterMDT.Object_API__c == 'Contract__c'){
                contractFields += meterMDT.Field_API__c +',';
            }
            if(meterMDT.Meter_Mobility_History__c ){
                mappingFieldsMobilityMap.put(meterMDT.Field_API__c,meterMDT);
                if(meterMDT.Object_API__c == 'Meter__c' && meterMDT.Check_if_IsChanged__c){
                    ChangeFieldsMobilityToMDTMap.put(meterMDT.Field_API__c,meterMDT);
                }
            }
            if(meterMDT.Meter_Feature_History__c ){
            if(meterMDT.Object_API__c == 'Meter__c' && meterMDT.Check_if_IsChanged__c){
                ChangeFieldsFeatureToMDTMap.put(meterMDT.Field_API__c,meterMDT);
            }
                mappingFieldsFeatureMap.put(meterMDT.Field_API__c,meterMDT.Meter_Feature_History_API_Field__c);
                System.debug('***feature name ==> '+meterMDT.Meter_Feature_History_Feature_Name__c);
                if(meterMDT.Meter_Feature_History_Feature_Name__c == null){
                    featureMdtRecordsLst.add(meterMDT);
                }else{
                    if(!featureMdtMap.containsKey(meterMDT.Meter_Feature_History_Feature_Name__c)){
                        featureMdtMap.put(meterMDT.Meter_Feature_History_Feature_Name__c,new Map<String,Meters_Features_and_Mobility_History__mdt>());
                    }
                    if(meterMDT.Is_End_Date__c){
                        featureMdtMap.get(meterMDT.Meter_Feature_History_Feature_Name__c).put('End_Date',meterMDT);
                    }else{
                        featureMdtMap.get(meterMDT.Meter_Feature_History_Feature_Name__c).put(meterMDT.Meter_Feature_History_API_Field__c,meterMDT);
                    }
                    
                    // if(!featureMdtMap.containsKey(meterMDT.Meter_Feature_History_Feature_Name__c)){
                    //     featureMdtMap.put(meterMDT.Meter_Feature_History_Feature_Name__c,new List<Meters_Features_and_Mobility_History__mdt>());
                    // }
                    // featureMdtMap.get(meterMDT.Meter_Feature_History_Feature_Name__c).add(meterMDT);
                }
            }
        }
        System.debug('***mappingFieldsMobilityMap ==> '+mappingFieldsMobilityMap);
        System.debug('***featureMdtRecordsLst ==> '+featureMdtRecordsLst);
        System.debug('***ChangeFieldsMobilityToMDTMap ==> '+ChangeFieldsMobilityToMDTMap);
        contractFields = contractFields.removeEnd(',');
        String contractQuery =  'SELECT '+contractFields+' FROM Contract__c WHERE Id IN: contractIdsSet';
        System.debug('***contractQuery ==> '+contractQuery);
        contractMap = new Map<Id,Contract__c>((List<Contract__c>) Database.query(contractQuery));
        // TODO check is insert to create et of feature
        if(Trigger.isInsert){
            isInsert = true;
            buildNewMeterHistory(newMeterList,isInsert,mappingFieldsMobilityMap,contractMap,featureMdtRecordsLst,featureMdtMap);
        }else{
            isInsert = false;
            for(Meter__c newMeter : newMeterList){
                Boolean isApprovedMobility = false;
                featureDuplicate = '';
                String changesFeatureStr = '';
                Meter__c oldMeter = (Meter__c)oldMap.get(newMeter.Id);

                System.debug('meterNew==> ' + newMeter);
                System.debug('meterOld==> ' + oldMeter);
                //--1-- for on mobility changes fields 
                for(String meterFieldName : ChangeFieldsMobilityToMDTMap.keySet()){
                    System.debug('***meterFieldName ==> '+meterFieldName);
                    System.debug('***oldMeter.get(meterFieldName) ==> '+oldMeter.get(meterFieldName));
                    System.debug('***newMeter.get(meterFieldName) ==> '+newMeter.get(meterFieldName));
                    meterHistoryMDT = ChangeFieldsMobilityToMDTMap.get(meterFieldName);
                    if(oldMeter.get(meterFieldName) != newMeter.get(meterFieldName) && (!meterHistoryMDT.Approved_Mobility__c || (meterHistoryMDT.Approved_Mobility__c && !isApprovedMobility))){
                        isApprovedMobility = true;
                        rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
                        String startDateType = meterHistoryMDT.Start_Date_Type__c;
                        System.debug('***oldMeter.get(meterFieldName) ==> '+oldMeter.get(meterFieldName));
                        System.debug('***newMeter.get(meterFieldName) ==> '+newMeter.get(meterFieldName));
                        System.debug('***meterHistoryMDT ==> '+meterHistoryMDT);
                        if(!meterHistoryMDT.Approved_Mobility__c || (meterHistoryMDT.Approved_Mobility__c && newMeter.FutureMobilityDate__c	 != null && newMeter.FutureSupplierIDBN__c != null)){
                            Meter_Mobility_History__c newMeterMobilityTemp = MeterFeatureMobilityHistory.createUpdateRecord(newMeter,supplierInSettlementIEC,mappingFieldsMobilityMap,contractMap,isInsert,startDateType,rangeType);
                            if(!meterMobilityToInsertMap.containsKey(newMeter.Name+newMeter.Supplier_ID_BN__c+newMeterMobilityTemp.TextForDup__c)){
                                meterMobilityToInsertMap.put(newMeter.Name+newMeter.Supplier_ID_BN__c+newMeterMobilityTemp.TextForDup__c,newMeterMobilityTemp);
                            }
                        }
                    }else if (oldMeter.get(meterFieldName) != newMeter.get(meterFieldName) && newMeter.FutureMobilityDate__c != oldMeter.FutureMobilityDate__c && newMeter.FutureMobilityDate__c == null && 
                    newMeter.Meter_Last_Mobility_Date__c == oldMeter.Meter_Last_Mobility_Date__c && newMeter.Supplier_in_Settlement__c == oldMeter.Supplier_in_Settlement__c) {
                        isApprovedMobility = true;
                        rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
                        String startDateType = meterHistoryMDT.Start_Date_Type__c;
                        Meter_Mobility_History__c newMeterMobilityTemp = MeterFeatureMobilityHistory.createUpdateRecord(newMeter,supplierInSettlementIEC,mappingFieldsMobilityMap,contractMap,isInsert,startDateType,rangeType);
                        if(!meterMobilityToInsertMap.containsKey(newMeter.Name+newMeter.Supplier_ID_BN__c+newMeterMobilityTemp.TextForDup__c)){
                            meterMobilityToInsertMap.put(newMeter.Name+newMeter.Supplier_ID_BN__c+newMeterMobilityTemp.TextForDup__c,newMeterMobilityTemp);
                        }
                    }
                    //break;
                }
                //--2-- for on feature changes 
                for(String meterFieldName : ChangeFieldsFeatureToMDTMap.keySet()){
                    meterHistoryMDT = ChangeFieldsFeatureToMDTMap.get(meterFieldName);
                    if(oldMeter.get(meterFieldName) != newMeter.get(meterFieldName)){
                        if(!featureDuplicate.contains(meterHistoryMDT.Meter_Feature_History_Feature_Name__c + meterHistoryMDT.Is_End_Date__c)){
                            featureDuplicate += meterHistoryMDT.Meter_Feature_History_Feature_Name__c + meterHistoryMDT.Is_End_Date__c;
                            rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
                            featureNameToCreateSet = new Set<String>{meterHistoryMDT.Meter_Feature_History_Feature_Name__c};
                            String featureName = meterHistoryMDT.Meter_Feature_History_Feature_Name__c;
                            newMeterFeatureLst.add(MeterFeatureMobilityHistory.createMeterFeatureRecords(newMeter,featureName,rangeType,featureMdtRecordsLst,featureMdtMap,contractMap,meterHistoryMDT,isInsert));
                        }
                    }
                }
            }
            System.debug('***meterMobilityToInsert ==> '+meterMobilityToInsertMap);
            if(!meterMobilityToInsertMap.isEmpty()){
                //TODO database...
                Utils_Global_Functions.dmlOnObjectList(meterMobilityToInsertMap.values(),'Meter_Mobility_History__c','insert');
            }
            if(!newMeterFeatureLst.isEmpty()){
                //TODO database...
                Utils_Global_Functions.dmlOnObjectList(newMeterFeatureLst,'Meter_Feature_History__c','insert');
                //insert newMeterFeatureLst;
            }
        }
    } 

    public static void buildNewMeterHistory(List<Meter__c> newMeterList,Boolean isInsert,Map<String,Meters_Features_and_Mobility_History__mdt> mappingFieldsMobilityMap,Map<Id,Contract__c> contractMap,List<Meters_Features_and_Mobility_History__mdt> featureMdtRecordsLst,Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>> featureMdtMap){
        List<Meter_Feature_History__c> newMeterFeatureLst = new List<Meter_Feature_History__c>();
        List<Meter_Mobility_History__c> meterMobilityToInsert = new List<Meter_Mobility_History__c>();
        for(Meter__c newMtr : newMeterList){
            meterMobilityToInsert.add(MeterFeatureMobilityHistory.createUpdateRecord(newMtr,null,mappingFieldsMobilityMap,contractMap,isInsert,'0','Mobility'));
            for(String featureName : featureMdtMap.keySet()){
                System.debug('****featureName ==> '+featureName);
                for(String keyName : featureMdtMap.get(featureName).keySet()){
                    System.debug('****keyName ==> '+keyName);
                    Meters_Features_and_Mobility_History__mdt meterHistoryMDT = featureMdtMap.get(featureName).get(keyName);
                    newMeterFeatureLst.add(MeterFeatureMobilityHistory.createMeterFeatureRecords(newMtr,featureName,'Mobility',featureMdtRecordsLst,featureMdtMap,contractMap, meterHistoryMDT,isInsert));
                }
                
            }
            
        }
        System.debug('****meterMobilityToInsert ==> '+meterMobilityToInsert);
        System.debug('****newMeterFeatureLst ==> '+newMeterFeatureLst);
        if(!meterMobilityToInsert.isEmpty()){
            Utils_Global_Functions.dmlOnObjectList(meterMobilityToInsert,'Meter_Mobility_History__c','insert');
        }
        if(!newMeterFeatureLst.isEmpty()){
            Utils_Global_Functions.dmlOnObjectList(newMeterFeatureLst,'Meter_Feature_History__c','insert');
            //insert newMeterFeatureLst;
        }
    }
    
    public static void updateOnMeterChange (List<Meter__c> newList, Map<Id, Meter__c> oldMap){
        List<Meter__c> oldMeterToUpdateList = new List<Meter__c>();
        Map<String, Meter__c> oldMeterLongNumberToMetertMap = new Map<String, Meter__c>();
        Map<String, Meter__c> oldMeterLongNumberToOldMetertMap = new Map<String, Meter__c>();
        Map<String, List<Meter__c>> supplierIdToMeterListMap = new Map<String, List<Meter__c>>();
        Map<Id, String> meterIdToSupplierIdMap = new Map<Id, String>();

        for (Meter__c newMeter : newList) { 
            System.debug('***Old_Meter_Long_Number__c ==> '+newMeter.Old_Meter_Long_Number__c);
            System.debug('***Old_Meter_Long_Number_Pele__c ==> '+newMeter.Old_Meter_Long_Number_Pele__c);
            if (newMeter.Old_Meter_Long_Number__c != null && newMeter.Old_Meter_Long_Number__c != newMeter.Old_Meter_Long_Number_Pele__c) {
                if (newMeter.HistoricalDistributor__c != null) {
                    if (!supplierIdToMeterListMap.containsKey(newMeter.HistoricalDistributor__c)) {
                        supplierIdToMeterListMap.put(newMeter.HistoricalDistributor__c, new List<Meter__c>());
                        // System.debug('Case- Historical');
                    }
                    supplierIdToMeterListMap.get(newMeter.HistoricalDistributor__c).add(newMeter);
                    meterIdToSupplierIdMap.put(newMeter.Id, newMeter.HistoricalDistributor__c);
                } else {
                    if (!supplierIdToMeterListMap.containsKey(System.Label.ID_IECIL)){
                        supplierIdToMeterListMap.put(System.Label.ID_IECIL, new List<Meter__c>());
                        // System.debug('Case- IECIL');
                    }
                    supplierIdToMeterListMap.get(System.Label.ID_IECIL).add(newMeter);
                    meterIdToSupplierIdMap.put(newMeter.Id, System.Label.ID_IECIL);
                }
                oldMeterLongNumberToMetertMap.put(newMeter.Old_Meter_Long_Number__c, newMeter);
                newMeter.Old_Meter_Long_Number_Pele__c = newMeter.Old_Meter_Long_Number__c;
            }
        }
        System.debug('###newMeters==> ' + newList);
        System.debug('###oldMeterLongNumberToMetertMap==> ' + oldMeterLongNumberToMetertMap);
        System.debug('###supplierIdToMeterListMap==> ' + supplierIdToMeterListMap);
        System.debug('###meterIdToSupplierIdMap==> ' + meterIdToSupplierIdMap);
        if (!oldMeterLongNumberToMetertMap.isEmpty()) {
            for (Meter__c oldMeter : [SELECT Id, Name, Status__c, Supplier_in_Settlement__c, Removal_Date__c, Meter_Last_Mobility_Date__c, HistoricalDistributor__c,LastMeterReadTypeForMobility__c, Meter_Removal_Date__c, Meter_Installation_Date__c
                                    FROM Meter__c
                                    WHERE Name IN: oldMeterLongNumberToMetertMap.keySet()]) {
            
                if ((oldMeter.Meter_Installation_Date__c == null || oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Meter_Removal_Date__c >= oldMeter.Meter_Installation_Date__c) && (oldMeter.Status__c != 'Removed/Replaced' || oldMeter.Removal_Date__c != oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Meter_Removal_Date__c || 
                oldMeter.Supplier_in_Settlement__c != meterIdToSupplierIdMap?.get(oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Id))) {
                    oldMeter.Status__c = 'Removed/Replaced';
                    oldMeter.Removal_Date__c = oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Meter_Removal_Date__c;
                    System.debug('###oldMeterMeter_Removal_Date==> ' + oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Meter_Removal_Date__c);
                    if(oldMeter.Supplier_in_Settlement__c != null && oldMeter.Supplier_in_Settlement__c != System.Label.ID_IECIL){
                        System.debug('###oldMeterRemoval_Date__c==> ' + oldMeter.Removal_Date__c);
                        System.debug('###oldMeterName==> ' + oldMeter.Name);
                        oldMeter.Meter_Last_Mobility_Date__c = (Date.valueOf(oldMeter.Removal_Date__c)).addDays(1);
                        if (oldMeter.HistoricalDistributor__c != null && oldMeter.HistoricalDistributor__c != System.Label.ID_IECIL) {
                            oldMeter.Supplier_in_Settlement__c = meterIdToSupplierIdMap?.get(oldMeterLongNumberToMetertMap?.get(oldMeter.Name).Id);
                        }else if (oldMeter.HistoricalDistributor__c == null || oldMeter.HistoricalDistributor__c == System.Label.ID_IECIL){
                            oldMeter.Supplier_in_Settlement__c = System.Label.ID_IECIL;
                        }
                   
                    
                }
                oldMeterToUpdateList.add(oldMeter);
            }
                oldMeterLongNumberToOldMetertMap.put(oldMeter.Name, oldMeter);
            }

            System.debug('###oldMeterLongNumberToOldMetertMap==> ' + oldMeterLongNumberToOldMetertMap);
            for (Meter__c newMeter : oldMeterLongNumberToMetertMap.values()) {
                if(newMeter.Supplier_in_Settlement__c != null && newMeter.LastMeterReadTypeForMobility__c == null && newMeter.LastMeterReadTypeForMobilityCD__c == null){
                    if (oldMeterLongNumberToOldMetertMap.containsKey(newMeter.Old_Meter_Long_Number__c) && oldMeterLongNumberToOldMetertMap.get(newMeter.Old_Meter_Long_Number__c).LastMeterReadTypeForMobility__c != null && oldMeterLongNumberToOldMetertMap.get(newMeter.Old_Meter_Long_Number__c).LastMeterReadTypeForMobility__c != '3' ) {
                        newMeter.LastMeterReadTypeForMobility__c = oldMeterLongNumberToOldMetertMap.get(newMeter.Old_Meter_Long_Number__c).LastMeterReadTypeForMobility__c;
                    }else if(newMeter.MeterReadType__c != null && newMeter.MeterReadType__c != '3'){
                        newMeter.LastMeterReadTypeForMobility__c = newMeter.MeterReadType__c;
                    }
                    if (newMeter.LastMeterReadTypeForMobilityCD__c == null && newMeter.LastMeterReadTypeForMobility__c != null ) {
                        newMeter.LastMeterReadTypeForMobilityCD__c = newMeter.Meter_Installation_Date__c?.Date();
                    }
                }
            }
            System.debug('###oldMeterToUpdateList==> ' + oldMeterToUpdateList);
            if (!oldMeterToUpdateList.isEmpty()) {
                Utils_Global_Functions.dmlOnObjectListWithLog(oldMeterToUpdateList, 'Meter__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
            }
        }
    }

    public static void onMeterRemoval (List<Meter__c> newList, Map<Id, Meter__c> oldMap){
        List<Meter__c> meterToUpdateList = new List<Meter__c>();
        System.debug('###NewMeters==> ' + newList);
        for (Meter__c newMeter : newList) {

           if (oldMap != null && newMeter.Meter_Removal_Date__c != oldMap.get(newMeter.Id).Meter_Removal_Date__c && newMeter.Meter_Removal_Date__c != null && newMeter.Old_Meter_Long_Number__c == null && (newMeter.Meter_Installation_Date__c == null || newMeter.Meter_Removal_Date__c >= newMeter.Meter_Installation_Date__c)) {
            meterToUpdateList.add(newMeter);
            }else if(oldMap == null && newMeter.Meter_Removal_Date__c != null && newMeter.Old_Meter_Long_Number__c == null &&(newMeter.Meter_Installation_Date__c == null ||  newMeter.Meter_Removal_Date__c >= newMeter.Meter_Installation_Date__c)){
                System.debug('oldMapppp+2' + oldMap);
                meterToUpdateList.add(newMeter);
            }
        }

        System.debug('###meterToUpdateList_Before==> ' + meterToUpdateList);
        if (!meterToUpdateList.isEmpty()) {
            for (Meter__c meter : meterToUpdateList) {
                meter.Removal_Date__c = meter.Meter_Removal_Date__c;
                meter.Status__c = 'Removed/Replaced';
                if(meter.Supplier_in_Settlement__c != null && meter.Supplier_in_Settlement__c != System.Label.ID_IECIL){
                    meter.Meter_Last_Mobility_Date__c = (Date.valueOf(meter.Meter_Removal_Date__c)).addDays(1);
                    if (meter.HistoricalDistributor__c != null && meter.HistoricalDistributor__c != System.Label.ID_IECIL) {
                        meter.Supplier_in_Settlement__c = meter.HistoricalDistributor__c;
                    }else if (meter.HistoricalDistributor__c == null || meter.HistoricalDistributor__c == System.Label.ID_IECIL){
                        meter.Supplier_in_Settlement__c = System.Label.ID_IECIL;
                    }
                }
            }
        }
        System.debug('###meterToUpdateList_After==> ' + meterToUpdateList);
    }

    public static void changeContractOnMeter(List<Meter__c> newList , Map<Id,Meter__c> oldMap){
        Set<Id> contractId = new Set<Id>();
        List<Meter__c> meterToUpdateList = new List<Meter__c>();

        for(Meter__c newMeter : newList){
            //Meter__c oldMeter = (Meter__c) oldMap.get(newMeter.Id);
            if(oldMap == null || newMeter.Customer_Contract__c != oldMap.get(newMeter.Id).Customer_Contract__c){
                contractId.add(newMeter.Customer_Contract__c);
                meterToUpdateList.add(newMeter);
            }
        }
            
        if(!contractId.isEmpty()){
            Map<Id,Contract__c> contractByMeter = new Map<Id,Contract__c>( [SELECT Id, Future_Mobility_Date__c, Supplier_License__c, End_Date_Con__c, Status__c,Customer__c, Last_Mobility_Date__c, ID_BN_of_Future_Supplier__c, 
                                                                            Future_End_Deal_Date__c, Actual_Last_Mobility_Date__c
                                                                            FROM Contract__c
                                                                            WHERE Id IN: contractId]);
            for(Meter__c newMeter : meterToUpdateList){
                Contract__c newRelatedContract = contractByMeter.get(newMeter.Customer_Contract__c);
                if(newRelatedContract != null && newRelatedContract.Supplier_License__c != null && newRelatedContract.Supplier_License__c != System.Label.ID_IECIL && (newRelatedContract.Status__c == 'Active' || (newRelatedContract.Status__c == 'Inactive' && newMeter.Meter_Last_Mobility_Date__c <= newRelatedContract.End_Date_Con__c))){
                    if (newRelatedContract.Customer__c != null) {
                        newMeter.End_Customer__c = newRelatedContract.Customer__c;
                    }
                    if (newRelatedContract.Future_Mobility_Date__c != null) {
                        newMeter.FutureMobilityDate__c = newRelatedContract.Future_Mobility_Date__c;
                    }
                    if (newRelatedContract.Last_Mobility_Date__c != null) {
                        newMeter.Meter_Last_Mobility_Date__c = newRelatedContract.Last_Mobility_Date__c;
                    }
                    if (newRelatedContract.ID_BN_of_Future_Supplier__c != null) {
                        newMeter.FutureSupplierIDBN__c = newRelatedContract.ID_BN_of_Future_Supplier__c;
                    }
                    if (newRelatedContract.Future_End_Deal_Date__c != null) {
                        newMeter.FutureEndDealDate__c = newRelatedContract.Future_End_Deal_Date__c;
                    }
                    if (newRelatedContract.Actual_Last_Mobility_Date__c != null) {
                        newMeter.MeterActualLastMobilityDate__c = newRelatedContract.Actual_Last_Mobility_Date__c;
                    }
                    if (newMeter.LastMeterReadTypeForMobilityCD__c == null && newMeter.LastMeterReadTypeForMobility__c == null && (newMeter.MeterReadType__c == '1' || newMeter.MeterReadType__c == '2')){
                        newMeter.LastMeterReadTypeForMobility__c = newMeter.MeterReadType__c;
                        newMeter.LastMeterReadTypeForMobilityCD__c = newMeter.Meter_Installation_Date__c?.Date();
                    }
                    if(newRelatedContract.Supplier_License__c != null && newRelatedContract.Supplier_License__c != newMeter.Supplier_in_Settlement__c){
                        newMeter.Supplier_in_Settlement__c = newRelatedContract.Supplier_License__c;
                    }
                }
            }
        }
    }

    public static void updateMetersOnSupplierInSettlementChange(Map<Id, Meter__c> newMap, Map<Id, Meter__c> oldMap){

		List<Meter__c> meterToUpdateList = new List<Meter__c>();

		for (Meter__c newMeter : newMap.values()) {
			Meter__c oldMeter = oldMap.get(newMeter.Id);
			if (newMeter.Supplier_in_Settlement__c != oldMeter.Supplier_in_Settlement__c) {
				meterToUpdateList.add(newMeter);
			}
		}

		System.debug('##meterToUpdateList==> ' + meterToUpdateList);
        if (!meterToUpdateList.isEmpty()) {
            for (Meter__c meter : meterToUpdateList) {
                if (oldMap?.get(meter.Id).Supplier_in_Settlement__c != null && meter.PriorSupplierInSettlement__c != oldMap?.get(meter.Id).Supplier_in_Settlement__c ){
                    meter.PriorSupplierInSettlement__c = oldMap?.get(meter.Id).Supplier_in_Settlement__c;
                }
            }
        }
	}
}