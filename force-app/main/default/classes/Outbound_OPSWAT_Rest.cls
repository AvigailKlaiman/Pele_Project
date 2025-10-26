public with sharing class Outbound_OPSWAT_Rest{

    ENV__c env = ENV__c.getInstance();
    public final String END_POINT_URL_SCAN = 'callout:Opswat_' + env.Env_value__c + '/avbase64syncsf';
    public final String END_POINT_URL_GET = 'callout:Opswat_' + env.Env_value__c + '/getcleanfilebase64sf';

    public Response scanFileReq(Blob versionData, String fileNmae){ 
        Response resp = new Response();
        HttpResponse res = new HttpResponse();
        String body = '{"filename":"' + fileNmae + '", "file":"' + EncodingUtil.base64Encode(versionData) + '"}';
        Http http = new Http();
        Map<String, String> headers = new Map<String, String>{ 'Content-Type' => 'application/json' };
        HttpRequest req = generateRequest('POST', END_POINT_URL_SCAN, headers, body, 60000);
        try{
            res = http.send(req); 
            System.debug('res code: ' + res.getStatusCode());
            System.debug('res body: ' + res.getbody());
            resp = (Response)JSON.deserialize(res.getBody(), Response.class);
        } catch (Exception e){
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_OPSWAT_Rest', END_POINT_URL_SCAN, 'OPSWAT_SCAN', res.getBody());
        }

        return resp; 
    }

    public Response getCleanFileReq(String dataId){
        Response resp = new Response();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        Map<String, String> headers = new Map<String, String>{ 'Content-Type' => 'application/json', 'dataid' => dataId };
        HttpRequest req = generateRequest('GET', END_POINT_URL_GET, headers, null, 60000);
        try{
            res = new Http().send(req);
            resp = (Response)JSON.deserialize(res.getBody(),Response.class);
            System.debug('heap size after '+Limits.getHeapSize());

            //insert status code into the returned response //NEW R-01609
            if(res.getStatusCode() == 200){
                resp.status = 200;
            }
            else if(res.getStatusCode() == 401){
                resp.status = 401;
            }
            else if(res.getStatusCode() == 500){
                resp.status = 500;
            }


        } catch (Exception e){
            Utils_Global_Functions.insertLogWebService(e.getMessage(), 'Error', 'Outbound_OPSWAT_Rest', END_POINT_URL_GET, 'OPSWAT_GET_CLEAN_FILE', res.getBody());
        }
        
        return resp;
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

    public class Response{
        public Decimal status{get;set;}
        public Decimal result{get;set;}// <0 = good 1 = block 2 = renewed>
        public String description{get;set;}
        public String filename{get;set;}
        public String data_id{get;set;}
        public Boolean cdr{get;set;}
        public String cdrfile{get;set;}
    }

}