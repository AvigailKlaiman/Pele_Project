public with sharing class Shoval_UpdateContractsMetersDataMapping {

    public Account createAccountToUpsert(Inbound_Shoval_UpdateData.GeneralRequest req, Boolean isPrivate){
        Account accToUpsert = new Account();
        Map<String, Schema.RecordTypeInfo> acctRTMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        accToUpsert.ID_Type__c = req.contact.customerIDType;  
        req.contact.firstName = validateNameLength(req.contact.firstName);
        req.contact.lastName = validateNameLength(req.contact.lastName);
        accToUpsert.ConsumerName__c = String.isBlank(req.contact.lastName) ?  req.contact.firstName : req.contact.firstName + ' ' + req.contact.lastName;
        accToUpsert.Name = String.isBlank(req.contact.lastName) ?  req.contact.firstName : req.contact.firstName + ' ' + req.contact.lastName;
        accToUpsert.ID_BN__c = req.contact.customerID;
        if(isPrivate){      
            accToUpsert.RecordTypeId = acctRTMap.get('Private').getRecordTypeId();
        } else {
            accToUpsert.RecordTypeId = acctRTMap.get('Business').getRecordTypeId();
        }
        return accToUpsert;
    }

    public Meter__c createMeterToUpsert(Inbound_Shoval_UpdateData.Meter meter){
        Meter__c meterToUpsert = new Meter__c();
        meterToUpsert.VoltageShoval__c = meter.voltage;
        meterToUpsert.VoltageChangeDateShoval__c = meter.voltageChangeDate;
        meterToUpsert.MultiplyingFactor__c = meter.multiplyingFactor;
        meterToUpsert.Multiplying_Factor_Change_Date__c = meter.multiplyingFactorChangeDate;
        meterToUpsert.Name = meter.longMeterNumber;
        meterToUpsert.Meter_Code__c = meter.longNumber;
        meterToUpsert.ShortNumber__c = meter.shortNumber;
        meterToUpsert.Meter_Installation_Date__c = meter.meterInstallationDate;
        meterToUpsert.Old_Meter_Number__c = meter.oldMeterNumber;
        meterToUpsert.Old_Meter_Long_Number__c = meter.oldLongMeterNumber;
        meterToUpsert.Old_Meter_Code__c = meter.oldMeterCode;
        meterToUpsert.Meter_Removal_Date__c = meter.meterRemovalDate;
        meterToUpsert.MeterTypeShoval__c  = meter.meterType;
        meterToUpsert.KVA__c = meter.kva;
        meterToUpsert.KVA_Change_Date__c = meter.kvaChangeDate;
        meterToUpsert.Replacing_To_Smart_Meter__c = meter.replacingToSmartMeter;
        meterToUpsert.Continuous_Registration__c = meter.continuousRegistration == '0' ? 'Not Valid' : 'Valid';
        meterToUpsert.Meter_Management_System__c = meter.meterManagementSystem;        
        meterToUpsert.Commercial_Operation_Date__c = meter.commercialOperationDate;
        meterToUpsert.Date_Order_Opened_At_Shuval__c = meter.orderOpenedDate;//!!!NEW
        meterToUpsert.Fixed_Payment_Shoval__c = meter.fixedPayment;//!!!NEW
        meterToUpsert.Unified_Tariff__c = meter.unifiedTariff;//!!!NEW
        meterToUpsert.Maor_Rechovot__c = meter.maorRechovot;//!!!NEW
        meterToUpsert.Status__c = meter.status;//!!!NEW R-00804
        meterToUpsert.Port__c = meter.port;//!!!NEW R-00804
        meterToUpsert.Change_Date_Fixed_Payment__c = meter.changeDateFixedPayment;//!!!NEW R-01496
        meterToUpsert.HistoricalDistributor__c = System.Label.ID_IECIL; //!!!NEW R-01561
        meterToUpsert.MeterSettlementType__c = meter.meterSettlementType; //!!!NEW R-01608
        meterToUpsert.TechnologyType__c = meter.technologyType; //!!!NEW R-01608
        meterToUpsert.CurrentOrder__c = meter.currentOrder; //!!!NEW R-01608
        meterToUpsert.MeterSettlementTypeStartDate__c = meter.meterSettlementTypeStartDate; //!!!NEW R-01676
        meterToUpsert.MeterReadType__c = meter.meterReadType; //!!!NEW R-01911
        meterToUpsert.PredealFailurereason__c = meter.predealFailurereason; //!!!NEW R-01911
        meterToUpsert.PredealDoneBy__c = meter.predealDoneBy; //!!!NEW R-01911
        meterToUpsert.PredealReadDate__c = meter.predealReadDate; //!!!NEW R-01911
        meterToUpsert.SmartCapabilities__c = meter.smartCapabilities; //!!!NEW R-01911
        meterToUpsert.Last_S3_Run__c = DateTime.now();
        meterToUpsert.Manufacturer_Code_Distribution__c = meter.manufacturerCodeDistribution;//!!!NEW R-02316
        meterToUpsert.Urban_Premium__c = meter.urbanPremium;//!!!NEW R-02316
        meterToUpsert.Disconnected_Meter_Disconnection_Time__c = meter.DisconnectedMeterDisconnectionTime;//!!!NEW R-02316
        meterToUpsert.Disconnected_Meter_Connection_Time__c = meter.DisconnectedMeterConnectionTime;//!!!NEW R-02316
        meterToUpsert.Meter_Disconnected__c = meter.meterDisconnected;//!!!NEW R-02316
        if(meter.status == 'Valid'){
            meterToUpsert.Invalid_Meter_Date_From_S3__c = null;
        }else if(meter.status == 'Not Valid'){
            meterToUpsert.Invalid_Meter_Date_From_S3__c = Date.today();
        }
        return meterToUpsert;
    }

    public Request_Per_Meter__c createRequestPerMeterToInsert(Inbound_Shoval_UpdateData.RequestPerMeter requestPerMeter){ //!!!NEW R-01430
        Request_Per_Meter__c requestPerMeterToUpsert = new Request_Per_Meter__c();
        requestPerMeterToUpsert.Meter_Management_System__c = requestPerMeter.meterManagementSystem;
        requestPerMeterToUpsert.Multiplying_factor__c = requestPerMeter.multiplyingFactor;
        requestPerMeterToUpsert.Meter_Removal_Date__c = requestPerMeter.meterRemovalDate;
        requestPerMeterToUpsert.Meter_Installation_Date__c = requestPerMeter.meterInstallationDate;
        requestPerMeterToUpsert.Meter_Code__c = requestPerMeter.meterCode;
        requestPerMeterToUpsert.Short_Number__c = requestPerMeter.shortNumber;
        requestPerMeterToUpsert.Historical_Info_Data_Without_Meters__c = true;
        return requestPerMeterToUpsert;
    }

    public Contract__c createContractToUpsert(Inbound_Shoval_UpdateData.Contract contr){
        Contract__c contractToUpsert = new Contract__c();
        contractToUpsert.Name = contr.contractNumber; //Key
        contractToUpsert.Status__c = contr.status == '1' ? 'Active' : 'Inactive';
        contractToUpsert.End_Date_Con__c = contr.contractEndDate;
        contractToUpsert.Possible_To_Mobility__c = contr.isPossibleToMobility;
        contractToUpsert.Current_Mobility_Status__c = contr.currentMobilityStatus;        
        contractToUpsert.Private__c = contr.isPrivate;
        contractToUpsert.sector__c = contr.sector;
        contractToUpsert.Sector_Change_Date__c = contr.sectorChangeDate;
        contractToUpsert.POD_Installation_Number__c = contr.podInstallationNumber;
        contractToUpsert.Sub_frequency__c = contr.subFrequency;
        contractToUpsert.Start_Date_Sub_Frequency__c = contr.subFrequencyStartDate;
        contractToUpsert.End_Date_Sub_Frequency__c = contr.subFriquencyEndDate;
        contractToUpsert.Voluntary_dropping__c = contr.voluntaryDropping;
        contractToUpsert.End_Date_Voluntary_Dropping__c = contr.voluntaryDroppingEndDate;
        contractToUpsert.voluntaryDroppingStartDate__c = contr.voluntaryDroppingStartDate;
        if(contr.entitledToSocialRate != null){
            contractToUpsert.Entitled_to_social_rate__c = contr.entitledToSocialRate;
        }
        contractToUpsert.End_Date_Social_Tariff__c = contr.entitledToSocialRateEndDate;
        contractToUpsert.Concentrated_Deal__c = contr.concentratedDeal;
        contractToUpsert.Diesel_Generator_Arrangement__c = contr.dieselGeneratorArrangement;
        contractToUpsert.Diesel_Generator_Meter__c = contr.dieselGeneratorMeter;
        contractToUpsert.Start_Date_Diesel_Generator_Arrangement__c = contr.dieselGeneratorArrStartDate;
        contractToUpsert.End_Date_Diesel_Generator_Arrangement__c = contr.dieselGeneratorArrEndDate;
        contractToUpsert.Sub_parent_arrangement__c = contr.subParentArrangement;
        contractToUpsert.Network_Department__c = contr.networkDepartment;
        contractToUpsert.Execution_Center__c = contr.executionCenter;
        contractToUpsert.Taoz__c = contr.taoz;
        contractToUpsert.NoTransferReason__c = contr.noTransferReason;
        contractToUpsert.SocialTariffStartDate__c = contr.socialTariffStartDate;
        contractToUpsert.ContractAccountAuthorizationLevel__c = contr.accountAuthorizationLevel;
        contractToUpsert.Credit_for_Neto__c = contr.creditForNeto;
        contractToUpsert.PV_Meter_Exist__c = contr.pvMeterExist;
        contractToUpsert.City__c = contr.city;
        contractToUpsert.Street__c = contr.street;
        contractToUpsert.House_number__c = contr.houseNumber;
        contractToUpsert.Room_number__c = contr.appartmentNumber;
        contractToUpsert.Contract_Type__c = contr.contractType;//!!!NEW
        contractToUpsert.Old_Customer_Contract_Number__c = contr.oldCustomerContractNumber;//!!!NEW R-00815
        contractToUpsert.Mobility_Application_Date_To_IEC__c = contr.mobilityApplicationDateToIEC; //!!!NEW R-01393
        contractToUpsert.Contract_Starting_Date__c = contr.contractStartingDate;//!!!NEW R-01538
        contractToUpsert.ContractSettlementType__c = contr.contractSettlementType;//!!!NEW R-01676
        contractToUpsert.HistoricalDistributor__c = System.Label.ID_IECIL; //!!!NEW R-01561
        contractToUpsert.CustomerExchangeRangeStartDate__c	= contr.customerExchangeRangeStartDate;//!!!NEW R-02810
        return contractToUpsert;

    }
        private String validateNameLength(String nameStr){
            if(!String.isBlank(nameStr) && nameStr.length() > 21){
                nameStr = nameStr.substring(0, 22);
            }
            return nameStr;
    }
}