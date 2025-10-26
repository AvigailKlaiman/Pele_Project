public with sharing class Outbound_WSE_C1_REST implements Database.AllowsCallouts{
 
    ENV__c env = ENV__c.getInstance();
    public static String END_POINT_URL_DOCUMENTS = '';  
    public static String END_POINT_URL_LOGIN = '';
    public static Map<String,String> comdaC1MDT = new Map<String,String>(); 
    //public final String END_POINT_URL_LOGIN = '';
    
    static{
        for(Comda_C1__mdt c1 : [select id, field__c, value__c from Comda_C1__mdt]){
            comdaC1MDT.put(c1.field__c, c1.value__c);
        }
        END_POINT_URL_DOCUMENTS = comdaC1MDT.get('END_POINT_URL_DOCUMENTS');
        END_POINT_URL_LOGIN = comdaC1MDT.get('END_POINT_URL_LOGIN');
        
    }

    public HttpResponse sendPOAForSignature(String reqBody){
        //get bearer token first:
        String token = getBearerToken(); 
        String bearerToken = 'Bearer ' + token;
        
        Response resp = new Response();
        HttpResponse res = new HttpResponse();
        String body = reqBody;
        Http http = new Http();
        Map<String, String> headers = new Map<String, String>{ 'Content-Type' => 'application/json',
                                                                'Accept-Encoding' => 'gzip, deflate, br',
                                                                'Accept' => '*/*',
                                                                'Connection' => 'keep-alive',
                                                                'Authorization' => bearerToken
                                                                };
        HttpRequest req = generateRequest('POST', END_POINT_URL_DOCUMENTS, headers, body, 60000);
        //System.debug('c1 request after login: ' + req.getBody());
        try{
            res = http.send(req); 
            System.debug('res: ' + res.getbody());
        } catch (Exception e){
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_WSE_C1_REST', END_POINT_URL_DOCUMENTS, 'WSE_C1', res.getBody());
        }
        return res;
    }

    private HttpRequest generateRequest(String method, String endpoint, Map<String, String> headers, String body, Integer timeout){
        HttpRequest req = new HttpRequest();
        req.setMethod(method);
        req.setEndpoint(endpoint);
        if (!headers.isEmpty()){
            for (String header : headers.keySet()){
                req.setHeader(header, headers.get(header));
            }
        }
        if (body != null){
            req.setBody(body);
        }
        if (timeout != null){
            req.setTimeout(timeout);
        }
        return req;
    }

    private String getBearerToken (){
        HttpResponse res = new HttpResponse();
        ResponseLogin respWithToken = new ResponseLogin();
        Http http = new Http();
        String body = '{"name": "Ghost","password": "ghost123"}';
        Map<String, String> headers = new Map<String, String>{ 'Content-Type' => 'application/json',
                                                                'Accept-Encoding' => 'gzip, deflate, br',
                                                                'Accept' => '*/*',
                                                                'Connection' => 'keep-alive'
                                                            };
        HttpRequest reqForToken = generateRequest('POST', END_POINT_URL_LOGIN, headers, body, 60000);
        try{
            res = http.send(reqForToken); 
            respWithToken = (ResponseLogin)JSON.deserialize(res.getBody(), ResponseLogin.class);
        } catch (Exception e){
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_WSE_C1_REST', END_POINT_URL_LOGIN, 'WSE_C1_login', res.getBody());
        }

        return respWithToken.token; 
    }

    public class Response{
        public String wrapperInternalId{get;set;}
    }

    public class ResponseErr{
        public Map<String,String> error{get;set;}
        public String title{get;set;}
        public Integer status{get;set;}
    }
    
    public class ResponseLogin{
        public String token{get;set;}
    }
}