// Schedule the job to run every day at 6 PM.
//String cronExp = '0 0 18 * * ?';
//System.schedule('Case History Errors Log', cronExp, new CaseHistoryErrorsLogProcess_Batch());

global with sharing class CaseHistoryErrorsLogProcess_Batch implements Database.Batchable<sObject> ,Database.Stateful, Schedulable{
    public Database.QueryLocator start(Database.BatchableContext bc) {
        DateTime yesterday = DateTime.now().addDays(-1);
		String query = 'SELECT Id, POD__c, Meter_Management_System__c, Voltage__c, Multiplying_factor__c, ' +
                       'Meter_Installation_Date__c, Customer_Contract__c, Meter_Type__c, KVA__c, Voltage_Change_Date__c, ' +
                       'KVA_Change_Date__c, Old_Meter_Long_Number__c, Meter_Removal_Date__c, Removal_Date__c, ' +
                       'Multiplying_Factor_Change_Date__c, Replaced_Contract__c, Previous_Contract_Removal_Date__c, ' +
                       'Current_Errors__c, Meter_Code__c, Previous_Record__r.Voltage__c, Previous_Record__r.KVA__c, ' +
                       'Consumer_Name__c ' +
                       'FROM Meter_Historical_Tracking__c ' +
                       'WHERE CreatedDate >= :yesterday';
            return Database.getQueryLocator(query);
                    }

    public void execute(Database.BatchableContext bc, List<Meter_Historical_Tracking__c> MetersHistoryList) {
        List<Meter_Historical_Tracking__c> recordsToUpdate = new List<Meter_Historical_Tracking__c>();
        
        for (Meter_Historical_Tracking__c record : MetersHistoryList) {

            String currentErrors = '';
            // Condition 1:  Mandatory Fields
            if(record.POD__c == null || record.Meter_Management_System__c == null || record.Voltage__c == null || record.Multiplying_factor__c == null || record.Meter_Installation_Date__c == null || record.Customer_Contract__c == null || record.Meter_Type__c == null ||(( record.Meter_Type__c != 'PV' && record.Meter_Type__c != 'Neto' )&& record.KVA__c == null)){
                currentErrors += 'Mandatory Fields Are Missing;';
                System.debug('###record==> ' + record);
            }
            
            // Condition 2:Missing Values
            if ((record.Voltage__c == null && record.Voltage_Change_Date__c != null) ||
                (record.KVA__c == null && record.KVA_Change_Date__c != null) ||
                (record.Old_Meter_Long_Number__c == null && record.Meter_Removal_Date__c != null) ||
                (record.Multiplying_factor__c == null && record.Multiplying_Factor_Change_Date__c != null) ||
                (record.Replaced_Contract__c == null && record.Previous_Contract_Removal_Date__c != null)
                ){
                currentErrors +='Missing Value;';
            }
            
            // Condition 3: Is there a change date missing?
            if ((record.Voltage__c != null && (record.Previous_Record__r == null || record.Voltage__c != record.Previous_Record__r.Voltage__c) && record.Voltage_Change_Date__c == null) ||
                (record.KVA__c != null && (record.Previous_Record__r == null || record.KVA__c != record.Previous_Record__r.KVA__c) && record.KVA_Change_Date__c == null) ||
                (record.Old_Meter_Long_Number__c != null && record.Meter_Removal_Date__c == null) ||
                (record.Replaced_Contract__c != null && record.Previous_Contract_Removal_Date__c == null)){
                currentErrors +='Missing Changed Date;';
            }

            // Condition 4: Is voltage level match meter type?
            if (// Checking for Meter_Code__c with expected voltage "L"
                ((record.Meter_Code__c == '61' || record.Meter_Code__c == '63' || record.Meter_Code__c == '62' || record.Meter_Code__c == '64' || record.Meter_Code__c == '65' || record.Meter_Code__c == '66') && (record.Voltage__c != 'L' && record.Voltage__c != 'Low')) || 

                // Checking for Meter_Code__c with expected voltage "H"
                ((record.Meter_Code__c == '852' || record.Meter_Code__c == '853' || record.Meter_Code__c == '860') && (record.Voltage__c != 'H' && record.Voltage__c != 'High')) ||

                // Checking for Meter_Code__c with expected voltage "T"
                ((record.Meter_Code__c == '875' || record.Meter_Code__c == '8001' || record.Meter_Code__c == '8002' || record.Meter_Code__c == '8881' || record.Meter_Code__c == '8882') && (record.Voltage__c != 'T' && record.Voltage__c != 'Top')) 
             
                ){
                currentErrors += 'The Voltage Level Does Not Match;';
            }

            // Condition 5: Time is Wrong
            if((record.Multiplying_Factor_Change_Date__c != null && 
                    record.Multiplying_Factor_Change_Date__c.time().hour() == 0 && 
                    record.Multiplying_Factor_Change_Date__c.time().minute() == 0) 
                || 
                (record.Meter_Installation_Date__c != null && 
                    record.Removal_Date__c != null && 
                    record.Meter_Installation_Date__c.date() > record.Removal_Date__c.date())
            ) {
                currentErrors += 'Wrong Time;';
            }

            	currentErrors.removeEnd(';');
               // String errorsString = String.join(new List<String>(currentErrors), ';');
                record.Current_Errors__c = currentErrors;
                recordsToUpdate.add(record);
        }
        
        if(!recordsToUpdate.isEmpty()) {
            update recordsToUpdate;
        }
    }
    public void execute(SchedulableContext CS){
        Database.executeBatch(new CaseHistoryErrorsLogProcess_Batch());
    }

    public void finish(Database.BatchableContext bc) {
       
    }

}