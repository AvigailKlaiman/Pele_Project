@isTest
public class Inbound_Manam_RemoteReadingStatusTest {

    @TestSetup
    static void makeData(){
        Contract__c contr = new Contract__c(Status__c = 'Active', Private__c = true);
        insert contr;
        Meter__c meter = new Meter__c(Meter_Code__c = '1234', ShortNumber__c = '12345678', 
                                    Customer_Contract__c = contr.Id, MultiplyingFactor__c = 548);
        insert meter;
    }

    testMethod static void testAccountCreate() {
        Inbound_Manam_RemoteReadingStatus.Meter meter = new Inbound_Manam_RemoteReadingStatus.Meter();
        Inbound_Manam_RemoteReadingStatus.FullRequest req = new Inbound_Manam_RemoteReadingStatus.FullRequest();
        List<Inbound_Manam_RemoteReadingStatus.Meter> reqList = new List<Inbound_Manam_RemoteReadingStatus.Meter>();
        meter.meterCode = '1234';
        meter.meterNumberShort = '12345678';
        meter.status = 'Valid';
        meter.remoteMeterRead = true;
        reqList.add(meter);
        req.meterList = reqList;
        req.requestNumber = '1234567';
        Inbound_Manam_RemoteReadingStatus.FullResponse res = Inbound_Manam_RemoteReadingStatus.updateRRAndStatus(req);
        //System.assert(acct != null);
    }

}