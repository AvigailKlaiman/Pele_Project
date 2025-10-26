global inherited sharing class Outbound_WSE_C3_Rest implements Database.AllowsCallouts{

    public static Map<String, String> comdaC3MDT = new Map<String, String>();
    static{
        for(Comda_C3__mdt c3 : [select id, label, value__c from Comda_C3__mdt]){
            comdaC3MDT.put(c3.label, c3.value__c);
        }
    }

    public HttpResponse sendData(String wse_id, String BearerToken){
        String END_POINT = comdaC3MDT.get('END_POINT');
        HttpResponse response = new HttpResponse();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String endpoint = END_POINT+wse_id;
        System.debug('endpoint ----> ' + endpoint);
        request.setEndpoint(endpoint);
        request.setMethod('DELETE');
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');                                                    
        request.setHeader('Authorization', BearerToken); 
        try {
            response = http.send(request);
        } catch (Exception e) {
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_WSE_C3_REST', '/services/data/v55.0/composite', 'WSE_C3', response.getBody());
        }
        return response;
    }

    public String getBearerToken (){
        HttpResponse res = new HttpResponse();
        Outbound_WSE_C3_Rest.ResponseLogin respWithToken = new Outbound_WSE_C3_Rest.ResponseLogin();
        String END_POINT_FOR_LOGIN = comdaC3MDT.get('END_POINT_FOR_LOGIN');
        String body = comdaC3MDT.get('bodyForBearerToken');

        Http http = new Http();
        HttpRequest reqForToken = new HttpRequest();
        reqForToken.setEndpoint(END_POINT_FOR_LOGIN);
        reqForToken.setMethod('POST');
        reqForToken.setBody(body);
        reqForToken.setHeader('Content-Type', 'application/json;charset=UTF-8');                                                    
        reqForToken.setHeader('Accept-Encoding', 'gzip, deflate, br');                                                    
        reqForToken.setHeader('Accept', '*/*');                                                    
        reqForToken.setHeader('Connection', 'keep-alive');                                                    
        try{
            res = http.send(reqForToken); 
            System.debug('c3 response of login request ------> ' + JSON.serialize(res.getBody()));
            respWithToken = (Outbound_WSE_C3_Rest.ResponseLogin)JSON.deserialize(res.getBody(), Outbound_WSE_C3_Rest.ResponseLogin.class);
        } catch (Exception e){
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_WSE_C1_REST', END_POINT_FOR_LOGIN, 'WSE_C1_login', res.getBody());
        }
        System.debug('c3 bearer token returned from getBearerToken -----> ' + respWithToken.token);
        return respWithToken.token; 
    }

    public class ResponseLogin{
        public String token{get;set;}
    }

    
}