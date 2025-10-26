/*  * Web service for update data from Shoval - Customer, Contract, Meters - S3
    * @author         Yulia Liberman   <yliberman@deloitte.co.il>
    * @modifiedBy     Chana Erlich
    * @version        1.0
    * @created        07-01-2020
    * @modified       24-03-2025
    * @see            
    * ──────────────────────────────────────────────────────────────────────────────────────────────────
    * @changes
    * vX.X           
    * YYYY-MM-DD     
    * ─────────────────────────────────────────────────────────────────────────────────────────────────┘
*/
global with sharing class Inbound_Shoval_UpdateData {
    //!!!number of records you can process via DML - 10,000
    //!!!The maximum cumulative timeout for callouts by a single Apex transaction is 120 seconds
    //!!!50Mb limit on the request size (6MB / 12 MB based on context type)
    //!!! צריך להגדיר לצד השולח מה המקסימום שורות שאפשר לשלוח
    
        webservice static Inbound_Shoval_UpdateData.GeneralResponse updateContractMetersData(Inbound_Shoval_UpdateData.FullRequest request){    
            return Shoval_UpdateContractsMetersData.updateContractMetersData(request);    
        }
    
        global class FullRequest{
            webservice GeneralRequest[] genRequest;
        }
    
        global class GeneralRequest{
            webservice Account contact;
            webservice CustomerAuthorized customerAuthorized;
            webservice Contract[] contract;
        }
    
        global class Account{
            webservice String firstName;
            webservice String lastName;
            webservice String mobilePhone;
            webservice String email;
            webservice String customerID;
            webservice String customerIDType;
        }
    
        global class CustomerAuthorized{
            webservice String id;
            webservice String firstName;
            webservice String lastName;
            webservice Boolean authorizedSignature;
            webservice String mobilePhone;
            webservice String email;
        }
    
        global class Contract{
            webservice String contractNumber; //Key
            webservice String status;
            webservice Date contractEndDate;
            webservice Boolean isPossibleToMobility;
            webservice String currentMobilityStatus;        
            webservice Boolean isPrivate;
            webservice String sector;
            webservice Date sectorChangeDate;
            webservice String podInstallationNumber;
            webservice Boolean subFrequency;
            webservice Date subFrequencyStartDate;
            webservice Date subFriquencyEndDate;
            webservice Boolean voluntaryDropping;
            webservice Date voluntaryDroppingEndDate;
            webservice Date voluntaryDroppingStartDate;
            webservice Boolean entitledToSocialRate;
            webservice Date entitledToSocialRateEndDate;
            webservice Boolean concentratedDeal;
            webservice Boolean dieselGeneratorArrangement;
            webservice String dieselGeneratorMeter;
            webservice Date dieselGeneratorArrStartDate;
            webservice Date dieselGeneratorArrEndDate;
            webservice Boolean subParentArrangement;
            webservice String networkDepartment;
            webservice String executionCenter;
            webservice Boolean taoz;
            webservice String noTransferReason;
            webservice Date socialTariffStartDate;
            webservice String accountAuthorizationLevel;
            webservice Decimal creditForNeto;
            webservice Boolean pvMeterExist;
            webservice String city;
            webservice String street;
            webservice String houseNumber;
            webservice String appartmentNumber;
            webservice String contractType; //!!!NEW
            webservice String oldCustomerContractNumber; //!!!NEW R-00815
            webservice Date mobilityApplicationDateToIEC; // !!! NEW R-01393
            webservice Date contractStartingDate; //!!!NEW R-01538
            webservice Boolean contractSettlementType; //!!!NEW R-01676
            webservice RequestPerMeter[] requestsPerMeter; //!!!NEW R-01430
            webservice Date customerExchangeRangeStartDate;//!!!NEW R-02810
            webservice Meter[] meters;
        }
        
        global class Meter{
            webservice String voltage;
            webservice Date voltageChangeDate;
            webservice Decimal multiplyingFactor;
            webservice Datetime multiplyingFactorChangeDate;
            webservice String longMeterNumber;
            webservice String longNumber;
            webservice String shortNumber;
            webservice Datetime meterInstallationDate;
            webservice String oldMeterNumber;
            webservice String oldLongMeterNumber;
            webservice String oldMeterCode;
            webservice Datetime meterRemovalDate;
            webservice String meterType;
            webservice Decimal kva;
            webservice Date kvaChangeDate;
            webservice Boolean replacingToSmartMeter;
            webservice String continuousRegistration;
            webservice String meterManagementSystem;        
            webservice Date commercialOperationDate;
            webservice Date orderOpenedDate; //!!!NEW
            webservice String fixedPayment; //!!!NEW
            webservice Boolean unifiedTariff; //!!!NEW
            webservice Boolean maorRechovot; //!!!NEW
            webservice String status; //!!!NEW R-00804
            webservice Boolean port; //!!!NEW R-00804
            webservice Date changeDateFixedPayment; //!!!NEW R-01496
            webservice String meterSettlementType; //!!!NEW R-01608
            webservice String technologyType; //!!!NEW R-01608
            webservice String currentOrder; //!!!NEW R-01608
            webservice Date meterSettlementTypeStartDate; //!!!NEW R-01676
            webservice String predealDoneBy; //!!!NEW R-01911
            webservice String predealFailurereason; //!!!NEW R-01911
            webservice String meterReadType; //!!!NEW R-01911
            webservice Datetime predealReadDate; //!!!NEW R-01911
            webservice Boolean smartCapabilities; //!!!NEW R-01911
            webservice String manufacturerCodeDistribution;//!!!NEW R-02316
            webservice String urbanPremium;//!!!NEW R-02316
            webservice Datetime DisconnectedMeterDisconnectionTime;//!!!NEW R-02316
            webservice Datetime DisconnectedMeterConnectionTime;//!!!NEW R-02316
            webservice Boolean meterDisconnected;//!!!NEW R-02316

        }
    
        global class RequestPerMeter{ //!!!NEW R-01430
            webservice String meterManagementSystem;
            webservice Decimal multiplyingFactor;
            webservice Datetime meterRemovalDate;
            webservice Datetime meterInstallationDate;
            webservice String meterCode;
            webservice String shortNumber;
        }
        //************************** */
    
        global class GeneralResponse {
            webservice String requestStatus;
        }
    }