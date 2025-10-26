@isTest
private class LCBaseControllerTest {

    @isTest
    static void executeTest() {
        Test.startTest();
        LCBaseController.execute('LCSupplierApplicationFormController', new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void exception1Test() {
        Test.startTest();
        LCBaseController.execute('NoClass', new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void exception2Test() {
        Test.startTest();
        LCBaseController.execute('Response', new Map<String, Object>());
        Test.stopTest();
    }
}