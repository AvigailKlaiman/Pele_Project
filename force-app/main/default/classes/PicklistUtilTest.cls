@isTest
private class PicklistUtilTest {

    @isTest
    static void methodTest() {
        Test.startTest();
        PicklistUtil.buildPicklistMapping('Account', 'Type', false);
        Test.stopTest();
    }
}