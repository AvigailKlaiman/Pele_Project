public with sharing class MeterFeatureMobilityHistory {

    //-------- METER MOBILITY ----------//

    public static Meter_Mobility_History__c createUpdateRecord(Meter__c newMeter, Supplier_in_Settlement__c supplierInSettlementIEC, Map<String,Meters_Features_and_Mobility_History__mdt> mappingFields, Map<Id,Contract__c> contractMap, Boolean isInsert, String startDateType, String rangeType){
        
        Meter_Mobility_History__c newMeterMobility = new Meter_Mobility_History__c();
        Time newTime = Time.newInstance(00, 0, 0, 0);

        newMeterMobility.Range_Type__c = rangeType;  
        for(String fieldApiName : mappingFields.keySet()){
            Meters_Features_and_Mobility_History__mdt meterHistoryMDT = mappingFields.get(fieldApiName);
            if(fieldApiName.contains('Customer_Contract')){
                newMeterMobility.put(mappingFields.get(fieldApiName).Meter_Mobility_History_Field_API__c, contractMap.get(newMeter.Customer_Contract__c).get('Name'));//getFieldType(fieldApiName,newMeterMobility,mappingFields.get(fieldApiName).Meter_Mobility_History_Field_API__c,newMeter);
            }else{
                System.debug('*** meterHistoryMDT.Object_API__c => '+meterHistoryMDT.Object_API__c);
                if(meterHistoryMDT.Object_API__c == 'Contract__c'){
                    System.debug('*** contractMap => '+contractMap);
                    newMeterMobility.put(mappingFields.get(fieldApiName).Meter_Mobility_History_Field_API__c,contractMap.get(newMeter.Customer_Contract__c).get(fieldApiName));
                }else{
                    newMeterMobility.put(mappingFields.get(fieldApiName).Meter_Mobility_History_Field_API__c,newMeter.get(fieldApiName));
                }
            }
        }
        if(rangeType == 'Approved Mobility' && newMeter.Supplier_in_Settlement__c == null){
            newMeterMobility.Supplier__c = supplierInSettlementIEC.Supplier__c;
            newMeterMobility.Current_ID_BN__c = supplierInSettlementIEC.Supplier__r.ID_BN__c;
            newMeterMobility.Noga_ID__c = supplierInSettlementIEC.Hanam_ID__c;
            newMeterMobility.Settlement_Name__c = supplierInSettlementIEC.Supplier__r.Name;
            newMeterMobility.Settlement_Type__c = supplierInSettlementIEC.Supplier__r.RecordType.Name;
            newMeterMobility.Supplier_in_Settlement__c = supplierInSettlementIEC.Id;
        }
        if(isInsert){
            if(newMeter.Meter_Installation_Date__c != null){
                newMeterMobility.Start_Date__c = newMeter.Meter_Installation_Date__c;
            }else{
                newMeterMobility.Start_Date__c = DateTime.newInstance(date.today(), newTime);
            }
        }else{
            if(rangeType == 'Mobility'){
                if(newMeter.Meter_Last_Mobility_Date__c != null){
                    newMeterMobility.Start_Date__c = DateTime.newInstance(newMeter.Meter_Last_Mobility_Date__c, newTime);
                }else{
                    newMeterMobility.Start_Date__c = DateTime.now();
                }            
            }else if(rangeType == 'Approved Mobility'){
                newMeterMobility.Start_Date__c = DateTime.newInstance(date.today(), newTime);
                
            }
        }
        // check null startdate from shoval
        if(newMeterMobility.Start_Date__c == null){
            if(startDateType == '0'){
                newMeterMobility.Start_Date__c = System.now();
            }
        }
        Business_Days_Calculation__c cs = Business_Days_Calculation__c.getOrgDefaults();
        if(Date.ValueOf(newMeterMobility.Start_Date__c) < Date.ValueOf(cs.Midnight_ISL_Timezone__c)){
            newMeterMobility.Change_Date__c = System.now();
            newMeterMobility.UpdateCancel_Info__c = 'Retro Auto Update';
        }
        newMeterMobility.TextForDup__c = String.valueOf(newMeterMobility.Start_Date__c) + newMeterMobility.Supplier__c+rangeType;
        return newMeterMobility;        
    }
    
    public static String getRangeType(Meters_Features_and_Mobility_History__mdt featureMDT){
        String rangeType;
        System.debug('**** featureMDT => '+featureMDT);
        if(featureMDT.Mobility__c){
            rangeType = 'Mobility';
        }else if(featureMDT.Approved_Mobility__c){
            rangeType='Approved Mobility';
        }else if(featureMDT.Ongoing__c){
            rangeType ='Ongoing' ;
        }
        System.debug('**** rangeType => '+rangeType);
        return rangeType;
    }

    public static Supplier_in_Settlement__c getSupplierInSettelmentDetails(){

        Supplier_in_Settlement__c supplierInSettlementIEC = new Supplier_in_Settlement__c();
        
        List<Supplier_in_Settlement__c> supplierInSettlementLst  = [ SELECT Id, Supplier__c, Supplier__r.ID_BN__c,Supplier__r.Name, Hanam_ID__c, Supplier__r.RecordType.Name
                                                                                                            FROM Supplier_in_Settlement__c
                                                                                                            WHERE Hanam_ID__c = 'IECIL'];
        if(supplierInSettlementLst.size() > 0){
            supplierInSettlementIEC = supplierInSettlementLst[0];
        }

        return supplierInSettlementIEC;
    }

    public static String getFieldType(String fieldApiName, String objName){

        //String fieldName = fieldApiName.substringAfter('.');
        SObjectType objType = Schema.getGlobalDescribe().get(objName);
        Map<String,Schema.SObjectField> mfields = objType.getDescribe().fields.getMap();

        //Map<String, Schema.SObjectField> mfields = Schema.SObjectType.Contract__c.fields.getMap();
        Schema.SObjectField field = mfields.get(fieldApiName);
        Schema.DisplayType FldType = field.getDescribe().getType();
        System.debug('***FldType => '+FldType);

        return String.ValueOf(FldType);
    }

    /*public static Meter_Mobility_History__c fieldTypeEvalue(String fieldApiName, Meter_Mobility_History__c newMeterMobility, String destinationField, Meter__c newMeter){
        String fieldName = fieldApiName.substringAfter('.');
        Map<String, Schema.SObjectField> M = Schema.SObjectType.Contract__c.fields.getMap();
        Schema.SObjectField field = M.get(fieldName);
        Schema.DisplayType FldType = field.getDescribe().getType();
        System.debug('***FldType => '+FldType);
        if(String.ValueOf(FldType) == 'DATE'){
            newMeterMobility.put(destinationField,(Date)newMeter.getSobject('Customer_Contract__r').get(fieldName));
        }else if(String.ValueOf(FldType) == 'STRING'){
            newMeterMobility.put(destinationField,(String)newMeter.getSobject('Customer_Contract__r').get(fieldName));
        }else if(String.ValueOf(FldType) == 'BOOLEAN'){
            newMeterMobility.put(destinationField,(BOOLEAN)newMeter.getSobject('Customer_Contract__r').get(fieldName));
        }
        return newMeterMobility;
    }*/

    //---------METER FEATURE----------//

    public static Meter_Feature_History__c createMeterFeatureRecords(Meter__c newMeter, String featureName,String rangeType,List<Meters_Features_and_Mobility_History__mdt> featureMdtRecordsLst,Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>> featureMdtMap , Map<Id,Contract__c> contractMap, Meters_Features_and_Mobility_History__mdt meterHistoryMDT, Boolean isInsert){
        // sett varibials
        List<Meter_Feature_History__c> newmeterFeatureToInsertLst = new List<Meter_Feature_History__c>();
        DateTime datetimeFieldVal;
        String startDateType = '';
        Meter_Feature_History__c newMeterFeatureForEndDate;
        Time newTime = Time.newInstance(00, 0, 0, 0);// todo if startdatetype = 1
        Business_Days_Calculation__c cs = Business_Days_Calculation__c.getOrgDefaults();
        String fieldDateName;
        DateTime startDateFieldVal;
        DateTime endDateFieldVal;
        DateTime todayDateTime = DateTime.now();
        String startdatetimeField;
        String endDateTimeField;
        String featureValue;


            Meter_Feature_History__c newMeterFeature = new Meter_Feature_History__c();
            for(Meters_Features_and_Mobility_History__mdt featureFiels : featureMdtRecordsLst){
                newMeterFeature.put(featureFiels.Meter_Feature_History_API_Field__c,newMeter.get(featureFiels.Field_API__c));
            }
            newMeterFeature.Feature_Name__c = featureName;
            startDateType = meterHistoryMDT.Start_Date_Type__c;
            // Feature Value
            if(featureMdtMap.get(featureName).containsKey('Feature_Value__c')){
                String FeatureValueAPIField = featureMdtMap.get(featureName).get('Feature_Value__c').field_API__c;
                if(meterHistoryMDT.Object_API__c == 'Contract__c'){
                    featureValue = String.valueOf(contractMap.get(newMeter.Customer_Contract__c).get(FeatureValueAPIField));
                }else{
                    if(meterHistoryMDT.Field_API__c == 'Customer_Contract__c'){
                       featureValue = String.valueOf(contractMap.get(newMeter.Customer_Contract__c).get('Name'));
                    }else{
                       featureValue = String.valueOf(newMeter.get(FeatureValueAPIField));
                    }
                }
            }
                if(meterHistoryMDT.is_end_date__c){
                    newMeterFeature.put('Feature_Value__c','false');
                }else{
                    newMeterFeature.put('Feature_Value__c',featureValue);
                }
            
            if(!meterHistoryMDT.Is_Not_Start_Date__c){

                if(featureMdtMap.get(featureName).containsKey('Start_Date__c')){
                    startdatetimeField = featureMdtMap.get(featureName).get('Start_Date__c')?.field_API__c;
                }
                if(featureMdtMap.get(featureName).containsKey('End_Date')){
                    endDateTimeField = featureMdtMap.get(featureName).get('End_Date')?.field_API__c;
                }
                if(startdatetimeField != null && endDateTimeField != null){
                    if(meterHistoryMDT.Object_API__c == 'Contract__c'){
                            startDateFieldVal = (DateTime)contractMap.get(newMeter.Customer_Contract__c).get(startdatetimeField);
                            endDateFieldVal = (DateTime)contractMap.get(newMeter.Customer_Contract__c).get(endDateTimeField);
                            
                        }else{
                            startDateFieldVal = (DateTime)newMeter.get(startdatetimeField);
                            endDateFieldVal = (DateTime)newMeter.get(endDateTimeField);
                        }
                    
                    if(meterHistoryMDT.Is_End_Date__c){
                        datetimeFieldVal = endDateFieldVal;
                    } else if(meterHistoryMDT.Is_SA__c && meterHistoryMDT.Meter_Feature_History_API_Field__c == 'Feature_Value__c' && featureValue == 'true'){
                            if(endDateFieldVal == null  || todayDateTime < endDateFieldVal){
                                datetimeFieldVal = startDateFieldVal;
                            }else if(todayDateTime > endDateFieldVal){
                                datetimeFieldVal = endDateFieldVal;
                            }
                        }else{
                            datetimeFieldVal = startDateFieldVal;
                        }
                }                    
                    if(isInsert && datetimeFieldVal == null){
                        datetimeFieldVal = cs.InsertVeryOldDate__c;
                        System.debug('***datetimeFieldVal 1==> '+datetimeFieldVal);

                    }else if(startDateType == '1' && datetimeFieldVal != null){
                        System.debug('***datetimeFieldVal update 2==> '+datetimeFieldVal);
                        datetimeFieldVal = DateTime.newInstance(datetimeFieldVal.date(), newTime);
                        System.debug('***datetimeFieldVal update 3==> '+datetimeFieldVal);
                    }
                    
					newMeterFeature.Start_Date__c = datetimeFieldVal;
                    
                    if(startDateType == '1' &&  newMeterFeature.Start_Date__c != null && !isInsert){
                        newMeterFeature.Start_Date__c = DateTime.newInstance(newMeterFeature.Start_Date__c.date(), newTime);
                        System.debug('***datetimeFieldVal update 4==> '+datetimeFieldVal);
                    }
                }  
                if(isInsert && newMeterFeature.Start_Date__c == null){
                   newMeterFeature.Start_Date__c = cs.InsertVeryOldDate__c;//DateTime.newInstance(1900, 1, 1, 23, 40, 0); //DateTime.newInstance(Date.newInstance(1900,1,1), newTime);
                   System.debug('***datetimeFieldVal 3==> '+newMeterFeature.Start_Date__c);
                }
                else if(startDateType == '0' && newMeterFeature.Start_Date__c == null && !meterHistoryMDT.Is_Not_Start_Date__c){
                    	newMeterFeature.Start_Date__c = DateTime.newInstance(System.TODAY(), newTime);
                	}
                if(Date.ValueOf(newMeterFeature.Start_Date__c) < Date.ValueOf(cs.Midnight_ISL_Timezone__c)){
                    newMeterFeature.Change_Date__c = System.now();
                    newMeterFeature.UpdateCancel_Info__c = 'Retro Auto Update';
                }
                
            if(startDateType != '0'){
                newMeterFeature.TextForDup__c = String.valueOf(newMeterFeature.Start_Date__c);
            }

            
            //newmeterFeatureToInsertLst.add(newMeterFeature);
            
        System.debug('***newmeterFeatureToInsertLst 3==> '+newmeterFeatureToInsertLst);
        return newMeterFeature;
    }
 
}