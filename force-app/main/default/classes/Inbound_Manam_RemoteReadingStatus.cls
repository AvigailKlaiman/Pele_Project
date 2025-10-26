/*  * Web service for Lead creation ALPHA-725
    * @author         Yulia Liberman   <yliberman@deloitte.co.il>
    * @modifiedBy     
    * @version        1.0
    * @created        27-12-2020
    * @modified       
    * @see            
    * ──────────────────────────────────────────────────────────────────────────────────────────────────
    * @changes
    * vX.X           
    * YYYY-MM-DD     
    * ─────────────────────────────────────────────────────────────────────────────────────────────────┘
*/

global with sharing class Inbound_Manam_RemoteReadingStatus {
    
    
    webservice static FullResponse updateRRAndStatus(FullRequest req){
        FullResponse res = new FullResponse();
        List<Meter__c> metersToUpdate = new List<Meter__c>();
        Map<String, Meter> metersMap = new Map<String, Meter>();
        List<String> shortNumSet = new List<String>();
        String reqNumber = req.requestNumber;
        Datetime nowDateTime = datetime.now();
        res.requestNumber = reqNumber;
        System.debug('req: '+req);
        if(req.meterList != null && req.meterList.size()>0){
            for(Meter met : req.meterList){
                System.debug('status: '+met.status);
                System.debug('remoteMeterRead: '+met.remoteMeterRead);

                metersMap.put(met.meterNumberShort+met.meterCode, met);
                shortNumSet.add(met.meterNumberShort);
            }
        }

        if(!metersMap.isEmpty()){
            for(Meter__c m : [SELECT Id, Meter_Code__c, ShortNumber__c, Status__c, RemoteMeterRead__c, Manam_ResponseNumber__c,
                                Manam_ResponseDate__c  
                              FROM Meter__c 
                              WHERE ShortNumber__c IN :shortNumSet]){
                System.debug('metersMap: '+metersMap);
                System.debug('meter: '+m);
                String key = m.ShortNumber__c+m.Meter_Code__c;
                if(metersMap.containsKey(key)){                    
                    String status = metersMap.get(key).status == '1' ? 'Valid' : metersMap.get(key).status == '2' ? 'Not Valid' : 'Not exist';
                    metersToUpdate.add(new Meter__c(Id = m.Id, 
                                                    Manam_ResponseNumber__c = reqNumber, 
                                                    Manam_ResponseDate__c = nowDateTime, 
                                                    RemoteMeterRead__c = metersMap.get(key).remoteMeterRead,
                                                    Status__c = status));
                }
            }

            if(metersToUpdate.size() > 0){
                try {
                    Utils_Global_Functions.dmlOnObjectList(metersToUpdate, 'Meter__c', 'update');
                    res.message = '0';
                } catch(DmlException e) {
                    System.debug('The following exception has occurred: ' + e.getMessage());
                    res.message = '1';
                }                
            } else {
                res.message = '1';
            }
        } else {
            res.message = '1';//'The meters list is Empty';
        }
        return res;
    }


    global class FullRequest{
        webservice String requestNumber;
        webservice Meter[] meterList;
    }

    global class Meter{
        webservice String meterCode;
        webservice String meterNumberShort;
        webservice String status;
        webservice Boolean remoteMeterRead;
    }

    global class FullResponse{
        webservice String requestNumber;
        webservice String message;
    }
}