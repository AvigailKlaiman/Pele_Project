public with sharing class Outbound_WSE_C3 implements Queueable, Database.AllowsCallouts{
    
    public void execute(QueueableContext QC) { 
        Outbound_WSE_C3_Object.Request req = new Outbound_WSE_C3_Object.Request();
        List<Power_of_Attorney__c> POAListForUpdate= new List<Power_of_Attorney__c>(); 
        
        //Login
        Outbound_WSE_C3_Rest c3 = new Outbound_WSE_C3_Rest (); 
        String token = c3.getBearerToken();
        String BearerToken = 'Bearer '+ token;

        //query
        List<Power_of_Attorney__c> POAList = [Select id, Id_Wes__c
                                            From Power_of_Attorney__c 
                                            Where (Signature_Type__c = 'Approved Signature' AND Status__c = 'Expired' 
                                                    AND Last_Date_to_Sign__c = YESTERDAY)];

        //callout
        if(POAList.size()>0){
            for(Power_of_Attorney__c POA : POAList){                                                      
                HttpResponse res = c3.sendData(POA.Id_Wes__c, BearerToken);
                if(res.getStatusCode() != 200) {
                    System.debug('The status code returned was not expected: ------> ' + res.getStatusCode() + ' ' + res.getStatus());
                } 
                else{
                    System.debug('c3 success: ------> ' +res.getBody());
                }
                System.debug('c3 response after login ------>' + JSON.serialize(res.getBody()));
                //update POAs after callout if needed
            }
        }        
    }

   
}