global with sharing class CreationMeterHistoryBatch implements Database.Batchable<sObject>, Schedulable{

    public Map<String,Meters_Features_and_Mobility_History__mdt> mappingFieldsMobilityMap;
    public String queryFields = '';
    public Supplier_in_Settlement__c supplierInSettlementIEC; // = MeterFeatureMobilityHistory.getSupplierInSettelmentDetails();

    global CreationMeterHistoryBatch(){
        mappingFieldsMobilityMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
        List<Meters_Features_and_Mobility_History__mdt> meterHistoryMDTLst = [SELECT  Meter_Mobility_History__c, Meter_Mobility_History_Field_API__c ,Check_if_IsChanged__c, Field_API__c, 
                                                                              Approved_Mobility__c, Mobility__c, Ongoing__c, Start_Date_Type__c , Object_API__c
                                                                              FROM Meters_Features_and_Mobility_History__mdt
                                                                              WHERE Meter_Mobility_History__c = TRUE];
        for(Meters_Features_and_Mobility_History__mdt meterMDT : meterHistoryMDTLst){
            mappingFieldsMobilityMap.put(meterMDT.Field_API__c, meterMDT);
            if(meterMDT.Object_API__c == 'Meter__c'){
                queryFields += meterMDT.Field_API__c +',';
            }
        }
        queryFields = queryFields.removeEnd(',');
        supplierInSettlementIEC = MeterFeatureMobilityHistory.getSupplierInSettelmentDetails();
    }



    global Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('***queryFields => ' + queryFields);
        String query = 'SELECT FlagForCreationOfHistory__c, ' +queryFields+' FROM Meter__c WHERE FlagForCreationOfHistory__c != null AND FutureMobilityDate__c = null';
        System.debug(query);
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Meter__c> newChangeMeterList) {
        System.debug('***mappingFieldsMobilityMap => ' + mappingFieldsMobilityMap);
        List<Meter_Mobility_History__c> meterMobilityToInsert = new List<Meter_Mobility_History__c>();

        Meters_Features_and_Mobility_History__mdt meterHistoryMDT = mappingFieldsMobilityMap.get('FutureMobilityDate__c');
        String rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
        String startDateType = meterHistoryMDT.Start_Date_Type__c;
        for(Meter__c newMeter : newChangeMeterList){
            meterMobilityToInsert.add(MeterFeatureMobilityHistory.createUpdateRecord(newMeter, supplierInSettlementIEC, mappingFieldsMobilityMap, null, false, startDateType, rangeType));
            newMeter.FlagForCreationOfHistory__c = null;
        }
        if(!meterMobilityToInsert.isEmpty()){
            //TODO database...
            Utils_Global_Functions.dmlOnObjectList(meterMobilityToInsert, 'Meter_Mobility_History__c', 'insert');
        }
        // TO DO
        update newChangeMeterList;
    }    

    public void finish(Database.BatchableContext BC) {
    }

    public void execute(SchedulableContext SC){
        Database.executeBatch(new CreationMeterHistoryBatch());
    }
    
}