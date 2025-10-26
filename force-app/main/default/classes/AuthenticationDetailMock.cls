@isTest
global with sharing class AuthenticationDetailMock implements HttpCalloutMock{
    
    global HTTPResponse respond(HTTPRequest req) {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"id":"320987175", '+
                     '"issued_at":"Jojojo", '+
                     '"instance_url":"https://iecom--gefendev.lightning.force.com/", '+
                     '"signature":"sign", '+
                     '"access_token":"123456776534"}');
        res.setStatusCode(200);
        return res;
    }

      // Mock class to simulate HTTP responses
      global class AuthenticationDetailMock2 implements HttpCalloutMock {
        global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"access_token":"mockAccessToken","issued_at":"mockIssuedAt","instance_url":"mockInstanceUrl","signature":"mockSignature","id":"mockId"}');
        res.setStatusCode(200);
        return res;
        }
    }
}