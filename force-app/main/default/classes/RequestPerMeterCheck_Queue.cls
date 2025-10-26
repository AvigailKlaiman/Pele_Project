public with sharing class RequestPerMeterCheck_Queue implements Queueable, Database.AllowsCallouts{
    public List<Meter__c> meterToUpdateList = new List<Meter__c>();
    Outbound_ManamMeterValidation.MeterList meterList = new Outbound_ManamMeterValidation.MeterList();
    String randomKey;


    public RequestPerMeterCheck_Queue(List<Meter__c> meterToUpdateList, String randomKey, Outbound_ManamMeterValidation.MeterList meterList) {
        this.meterToUpdateList = meterToUpdateList;
        this.randomKey = randomKey;
        this.meterList = meterList;
    }

    public void execute(QueueableContext qc){
        
        Outbound_ManamRequestMeter.BasicHttpBinding_IMeterValidationService req = new Outbound_ManamRequestMeter.BasicHttpBinding_IMeterValidationService();
        Outbound_ManamMeterValidation.ReturnCode res = new Outbound_ManamMeterValidation.ReturnCode();
        
        res = req.SendMeterList(randomKey, meterList);
        
        if(res.RcText == 'OK'){
            Utils_Global_Functions.dmlOnObjectList(meterToUpdateList, 'Meter__c', 'update');
        }
    }
}