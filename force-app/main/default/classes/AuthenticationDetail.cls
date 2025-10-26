public with sharing class AuthenticationDetail {

    private static ENV__c env = ENV__c.getInstance();
    private final static List<AuthenticationDetails__mdt> authDetailLst = [SELECT Id, ConsumerSecret__c, ConsumerKey__c, Password__c, UserName__c, EndPointURL__c 
                                                      FROM AuthenticationDetails__mdt
                                                      WHERE User__c = 'Integration'
                                                      AND Env__c =:env.Env_value__c LIMIT 1];
    private final static String END_POINT_URL = authDetailLst[0].EndPointURL__c;
    private final static String USERNAME = authDetailLst[0].UserName__c;
    private final static String PASSWORD = authDetailLst[0].Password__c;
    private final static String CONSUMER_KEY = authDetailLst[0].ConsumerKey__c;
    private final static String CONSUMER_SECRET = authDetailLst[0].ConsumerSecret__c;
    private final static String REQUEST_BODY = 'grant_type=password&client_id={0}&client_secret={1}&username={2}&password={3}';
    
    //To generate Access token Method
    private static OAuth getAccessToken(){
        if(Test.isRunningTest()){
            Test.setMock(HttpCalloutMock.class, new AuthenticationDetailMock());
        }
        try{
            System.debug('getAccessToken'); 
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(END_POINT_URL);
            req.setBody(String.format(REQUEST_BODY ,new string[]{CONSUMER_KEY, CONSUMER_SECRET, USERNAME, PASSWORD}));
            req.setClientCertificateName('Opswat');
            req.setTimeout(60000);

            HttpResponse res = http.send(req);
            OAuth objAuthenticationInfo = (OAuth)JSON.deserialize(res.getbody(), OAuth.class);
            System.debug('objAuthenticationInfo ' + objAuthenticationInfo); 
            return objAuthenticationInfo;
        }catch(CallOutException ce){
            throw ce;
        }
    }
    
    private static OAuth getAccessToken_JWTFlow(){
        
        if(Test.isRunningTest()){
             Test.setMock(HttpCalloutMock.class, new AuthenticationDetailMock.AuthenticationDetailMock2());
        }
        try{
            System.debug('getAccessToken'); 
            Auth.JWT jwt = new Auth.JWT();
            jwt.setSub(USERNAME); 
            jwt.setAud(END_POINT_URL); 
            jwt.setIss(CONSUMER_KEY);
            
            //Additional claims to set scope
            Map<String, Object> claims = new Map<String, Object>();
            claims.put('scope', 'scope name');
                
            jwt.setAdditionalClaims(claims);
    
            //Create the object that signs the JWT bearer token
            Auth.JWS jws = new Auth.JWS(jwt, 'Opswat');
            
            //Get the resulting JWS in case debugging is required
            String token = jws.getCompactSerialization();
            
            //Set the token endpoint that the JWT bearer token is posted to
            String tokenEndpoint = END_POINT_URL;
            
            //POST the JWT bearer token
            Auth.JWTBearerTokenExchange bearer = new Auth.JWTBearerTokenExchange(tokenEndpoint, jws);
            System.debug('***bearer => '+bearer);
            //Get the access token
            HttpResponse res = new HttpResponse();
            if(!Test.isRunningTest()){
                String accessToken = bearer.getAccessToken();
                res = bearer.getHttpResponse();
            }else{
                res.setBody('{"access_token":"mockAccessToken","issued_at":"mockIssuedAt","instance_url":"mockInstanceUrl","signature":"mockSignature","id":"mockId"}');
            }
            

            OAuth objAuthenticationInfo = (OAuth)JSON.deserialize(res.getBody(), OAuth.class);
            System.debug('objAuthenticationInfo ' + objAuthenticationInfo); 
            return objAuthenticationInfo;
        }catch(CallOutException ce){
            throw ce;
        }
    }
    
    //To get Access token property
    public static OAuth authenticationDetail{
        get{
            System.debug('authenticationDetail' + authenticationDetail); 
            if(authenticationDetail == null){
                authenticationDetail = getAccessToken_JWTFlow();
            }
            return authenticationDetail;
        }set;
    }
    
    //To get Access token property
    public static OAuth authenticationDetailNOJWT{
        get{
            System.debug('authenticationDetail' + authenticationDetailNOJWT); 
            if(authenticationDetailNOJWT == null){
                authenticationDetailNOJWT = getAccessToken();
            }
            return authenticationDetailNOJWT;
        }set;
    }
        
    //To get aouthentication detail Wrapper
    public class OAuth{
        public String id{get;set;}
        public String issued_at{get;set;}
        public String instance_url{get;set;}
        public String signature{get;set;}
        public String access_token{get;set;}    
    }  
}