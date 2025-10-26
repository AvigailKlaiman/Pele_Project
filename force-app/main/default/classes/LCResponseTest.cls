@isTest
private class LCResponseTest {

    @isTest
    static void responseTest() {
        Test.startTest();
        LCResponse res0 = new LCResponse(true, 1, 1, 'success');
        LCResponse res1 = new LCResponse(true, 'success');
        LCResponse res2 = new LCResponse('success');
        LCResponse res3 = new LCResponse();
        try {
            insert new Account();
        } catch (Exception e) {
            LCResponse res4 = new LCResponse(e);
        }
        Test.stopTest();
    }
}