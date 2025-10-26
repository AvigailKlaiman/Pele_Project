@isTest
public with sharing class Shoval_UpdateDataQueueTest {
   
    @isTest
    public static void updateContractMetersDataTest(){
        Inbound_Shoval_UpdateData.FullRequest fullReq = new Inbound_Shoval_UpdateData.FullRequest();
        fullReq.genRequest = createGeneralRequest(false);

        Test.startTest();
        Inbound_Shoval_UpdateData.GeneralResponse resp = Shoval_UpdateContractsMetersData.updateContractMetersData(fullReq);
        Test.stopTest();
    }

    private static List<Inbound_Shoval_UpdateData.GeneralRequest> createGeneralRequest(Boolean isPrivate){
        List<Inbound_Shoval_UpdateData.GeneralRequest> genReqList = new List<Inbound_Shoval_UpdateData.GeneralRequest>();
        Inbound_Shoval_UpdateData.GeneralRequest genReq = new Inbound_Shoval_UpdateData.GeneralRequest();
        genReq.contact = createAcc();
        genReq.contract = createContractList(isPrivate);
        genReq.customerAuthorized = createCustomerAuthorized();
        genReqList.add(genReq);
        return genReqList;
    }  

    private static Inbound_Shoval_UpdateData.Account createAcc(){
        Inbound_Shoval_UpdateData.Account acc = new Inbound_Shoval_UpdateData.Account();

        acc.firstName = 'Test';
        acc.lastName = 'Testovich';
        acc.mobilePhone = '0546233193';
        acc.email = 'thebestcustomer@testmail.com';
        acc.customerID  = '333873768';
        acc.customerIDType = 'ID';   
        return acc;
    }

    private static List<Inbound_Shoval_UpdateData.Contract> createContractList(Boolean isPrivate){
        List<Inbound_Shoval_UpdateData.Contract> contractList = new List<Inbound_Shoval_UpdateData.Contract>();
        Inbound_Shoval_UpdateData.Contract contract = new Inbound_Shoval_UpdateData.Contract();
        Inbound_Shoval_UpdateData.Contract contract2 = new Inbound_Shoval_UpdateData.Contract();

        contract.contractNumber = '123456789987654321'; //Key
        contract.status = 'Active';
        contract.contractEndDate = Date.today().addYears(1);
        contract.isPossibleToMobility = false;
        contract.currentMobilityStatus = 'Statusss';        
        contract.isPrivate = isPrivate;
        contract.subFrequency = false;
        contract.voluntaryDropping = false;
        contract.entitledToSocialRate = true;
        contract.concentratedDeal = false;
        contract.dieselGeneratorArrangement = false;
        contract.dieselGeneratorMeter = '1234567898';
        contract.subParentArrangement = false;
        contract.taoz = false;
        contract.pvMeterExist = false;
        contract.meters = createMeterList();
        contractList.add(contract);
        
        contract2.contractNumber = '123556789937654325';
        contract2.isPrivate = isPrivate;
        contract2.requestsPerMeter = createRequestPerMeterList();
        contractList.add(contract2);
        return contractList;
    }

    private static Inbound_Shoval_UpdateData.CustomerAuthorized createCustomerAuthorized(){
        Inbound_Shoval_UpdateData.CustomerAuthorized custAuth = new Inbound_Shoval_UpdateData.CustomerAuthorized();

        custAuth.id = '320987175';
        custAuth.firstName = 'Jack';
        custAuth.lastName = 'Daniels';
        custAuth.authorizedSignature = true;
        custAuth.mobilePhone = '0547673456';
        custAuth.email = 'jackdaniels@testmail.com';
        return custAuth;
    }

    private static List<Inbound_Shoval_UpdateData.Meter> createMeterList(){
        List<Inbound_Shoval_UpdateData.Meter> meterList = new List<Inbound_Shoval_UpdateData.Meter>();
        Inbound_Shoval_UpdateData.Meter meter = new Inbound_Shoval_UpdateData.Meter();
        Inbound_Shoval_UpdateData.Meter meter2 = new Inbound_Shoval_UpdateData.Meter();
        Inbound_Shoval_UpdateData.Meter meter3 = new Inbound_Shoval_UpdateData.Meter();

        meter.voltage = 'Low';
        meter.voltageChangeDate = Date.today();
        //meter.multiplyingFactor = 22;
        meter.multiplyingFactorChangeDate = System.now();
        meter.longMeterNumber = '123456789987654321';
        meter.longNumber = '1234';
        meter.shortNumber = '87654321';
        meter.meterInstallationDate = System.now().addMonths(-2);
        meter.replacingToSmartMeter = false;
        meter.meterType = 'Main';
        meter.kva = 200;
        meter.kvaChangeDate = Date.today().addDays(-10);
        meter.continuousRegistration = 'Valid';
        meter.maorRechovot = false;
        meter.unifiedTariff = false;
        meter.port = false;
        meter.status = 'Not Valid';
        meterList.add(meter);
        
        meter2.voltage = 'Low';
        meter2.voltageChangeDate = Date.today();
        //meter2.multiplyingFactor = 22;
        meter2.multiplyingFactorChangeDate = System.now();
        meter2.longMeterNumber = '123456789987654322';
        meter2.longNumber = '1235';
        meter2.shortNumber = '87654322';
        meter2.meterInstallationDate = System.now().addMonths(-2);
        meter2.replacingToSmartMeter = false;
        meter2.meterType = 'Neto';
        meter2.kva = 200;
        meter2.kvaChangeDate = Date.today().addDays(-10);
        meter2.continuousRegistration = 'Valid'; 
        meter2.maorRechovot = false;
        meter2.unifiedTariff = false;
        meter2.port = false;
        meterList.add(meter2);


        //meter3 not in use - can remove        
        meter3.voltage = 'Low';
        meter3.voltageChangeDate = Date.today();
        //meter3.multiplyingFactor = 22;
        meter3.multiplyingFactorChangeDate = System.now();
        meter3.longMeterNumber = '123456789987654327';
        meter3.longNumber = '1237';
        //meter3.shortNumber = '87654335';
        meter3.meterInstallationDate = System.now().addMonths(-2);
        meter3.replacingToSmartMeter = false;
        meter3.meterType = 'Neto';
        meter3.kva = 200;
        meter3.kvaChangeDate = Date.today().addDays(-10);
        meter3.continuousRegistration = 'Valid'; 
        meter3.maorRechovot = false;
        meter3.unifiedTariff = false;
        meter3.port = false;
        meterList.add(meter3);
        return meterList;
    }

    private static List<Inbound_Shoval_UpdateData.RequestPerMeter> createRequestPerMeterList(){
        List<Inbound_Shoval_UpdateData.RequestPerMeter> rpmList = new List<Inbound_Shoval_UpdateData.RequestPerMeter>();
        Inbound_Shoval_UpdateData.RequestPerMeter rpm = new Inbound_Shoval_UpdateData.RequestPerMeter();
        Inbound_Shoval_UpdateData.RequestPerMeter rpm2 = new Inbound_Shoval_UpdateData.RequestPerMeter();
        
        rpm.meterManagementSystem = 'MDM';
        rpm.meterCode = '4635';
        rpm.shortNumber = '15059750';
		rpmList.add(rpm);
        
        rpm2.meterManagementSystem = 'MDM';
        rpm2.meterCode = '4636';
        rpm2.shortNumber = '15059751';
		rpmList.add(rpm2);
        return rpmList;
    }


}