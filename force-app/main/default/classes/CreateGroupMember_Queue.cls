public with sharing class CreateGroupMember_Queue implements Queueable{

    public List<GroupMember> groupMemberToInsert;
    public List<QueueSobject> sobjectQueueToInsert;

    public CreateGroupMember_Queue(List<GroupMember> groupMemberToInsert,List<QueueSobject> sobjectQueueToInsert){
        this.groupMemberToInsert = groupMemberToInsert;
        this.sobjectQueueToInsert = sobjectQueueToInsert;
        
    }

    public void execute(QueueableContext context) {
        System.debug('***sobjectQueueToInsert => '+sobjectQueueToInsert);
        Database.SaveResult[] sobjectQueueSRlist = Database.insert(sobjectQueueToInsert, false);
        for (Database.SaveResult sr : sobjectQueueSRlist) {
            if(sr.isSuccess()) {
            }else{
                for(Database.Error err : sr.getErrors()) {
                    String errMsg = err.getMessage();
                    System.debug(errMsg);
                }
            }
        }
        System.debug('***groupMemberToInsert => '+groupMemberToInsert);
        Database.SaveResult[] groupMemberSRlist = Database.insert(groupMemberToInsert, false);
        for (Database.SaveResult sr : groupMemberSRlist) {
            if(sr.isSuccess()) {
            }else{
                for(Database.Error err : sr.getErrors()) {
                    String errMsg = err.getMessage();
                    System.debug(errMsg);
                }
            }
        }
    }
}