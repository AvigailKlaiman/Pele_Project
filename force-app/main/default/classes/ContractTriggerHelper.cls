/*
Task: R-02772
Last Modified By: Chana Erlich
Last Modified Date: 22/05/2025
*/
public with sharing class ContractTriggerHelper{
	public static final String TRiGGER_CLASS_NAME = 'ContractTriggerHelper';

	public static void assginOwnerQueue(List<Contract__c> newContractList, Map<Id,Contract__c> oldMap){
		List<Contract__c> contractToAssginOwner = new List<Contract__c>();
		if(oldMap != null){
			for(Contract__c newContr : newContractList){
				if(newContr.Supplier_License__c != oldMap.get(newContr.Id).Supplier_License__c){
					contractToAssginOwner.add(newContr);
				}
			}
			assginOwnerQueueWithRelevantRecords(contractToAssginOwner);
		}else{
			assginOwnerQueueWithRelevantRecords(newContractList);
		}
	}

  	 public static void assginOwnerQueueWithRelevantRecords(List<Contract__c> newContractList){
        
        Map<String,String> supplierQueueIDMap = Utils_Global_Functions.assginOwnerQueueUtils(newContractList);

		for(Contract__c newContractOwner : newContractList){
            if(supplierQueueIDMap.get(newContractOwner.Supplier__c)==null){
                newContractOwner.OwnerId = Label.PELE_Automation_ID;
            }else{
              	newContractOwner.OwnerId = supplierQueueIDMap.get(newContractOwner.Supplier__c);
            }
		}
	}

	public static void createMeterHistory(List<Contract__c> newList, Map<Id, Contract__c> oldMap){

		Set<Id> oldContractIds = new Set<Id>();
		Set<Id> relevantMeterIds = new Set<Id>();
		Set<String> fieldsToCheck = new Set<String>();
		String meterFieldsSet = '';
		Map<String, String> meterFieldsMapping = new Map<String, String>();
		Map<String, String> contractFieldsMapping = new Map<String, String>();
		Map<Id, Meter__c> meterMap = new Map<Id, Meter__c>();
		List<Meter_Historical_Tracking__c> meterHistToInsert = new List<Meter_Historical_Tracking__c>();
		List<Meter_Historical_Tracking__c> meterHistToUpdate = new List<Meter_Historical_Tracking__c>();
		Set<String> supplierIDBNSet = new Set<String>();
		Map<String, Id> accountIDQueueMap = new Map<String, Id>();


		for (Historical_Tracking__mdt meterTrack : [SELECT Id, Object_API__c, API_Field__c, Check_if_IsChanged__c, For_History_Record__c, Meter_Historical_Tracking_Field__c
		                                            FROM Historical_Tracking__mdt]){
			if (meterTrack.Check_if_IsChanged__c && meterTrack.Object_API__c == 'Contract__c'){
				fieldsToCheck.add(meterTrack.API_Field__c);
			}
			if (meterTrack.For_History_Record__c && meterTrack.Object_API__c == 'Contract__c'){
				contractFieldsMapping.put(meterTrack.API_Field__c, meterTrack.Meter_Historical_Tracking_Field__c);
			} else if (meterTrack.For_History_Record__c && meterTrack.Object_API__c == 'Meter__c'){
				meterFieldsMapping.put(meterTrack.API_Field__c, meterTrack.Meter_Historical_Tracking_Field__c);
				meterFieldsSet = meterFieldsSet == '' ? meterTrack.API_Field__c + ',' : meterFieldsSet + meterTrack.API_Field__c + ',';
			}
		}
		meterFieldsSet = meterFieldsSet.removeEnd(',');
		for (Contract__c contr : newList){
			Boolean isChanged = false;
			try{
				for (String fildName : fieldsToCheck){
					if (oldMap != null && oldMap.containsKey(contr.Id) && contr.get(fildName) != oldMap.get(contr.Id).get(fildName)){
						isChanged = true;
					}
				}
			} catch (Exception exp){
				Utils_Global_Functions.insertLogTrigger(exp.getMessage()+'\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME);
			}
			if (isChanged){
				oldContractIds.add(contr.Id);
			}
		}

		if (oldContractIds.size() > 0){
			//GET THE LATEST METER HISTORY
			Map<Id, Id> histTrackMap = new Map<Id, Id>();
			Map<Id, Set<Id>> contrToMeterIdsMap = new Map<Id, Set<Id>>();
			Map<Id, Decimal> histTrackNumMap = new Map<Id, Decimal>();

			//String query = 'SELECT End_Customer__r.SupplierQueueId__c, ' + meterFieldsSet + ' FROM Meter__c WHERE Customer_Contract__c IN: oldContractIds';
			String query = 'SELECT Supplier_ID_BN__c,' + meterFieldsSet + ' FROM Meter__c WHERE Customer_Contract__c IN: oldContractIds';
			System.debug('********query: ' + query);
			List<Meter__c> meterList = Database.query(query);
			for (Meter__c meter : meterList){
				meterMap.put(meter.Id, meter);
				supplierIDBNSet.add(meter.Supplier_ID_BN__c);
				if (!contrToMeterIdsMap.containsKey(meter.Customer_Contract__c)){
					contrToMeterIdsMap.put(meter.Customer_Contract__c, new Set<Id>{meter.Id});
				} else{
					contrToMeterIdsMap.get(meter.Customer_Contract__c).add(meter.Id);
				}
				relevantMeterIds.add(meter.Id);
			}

			//get queues 
			for(Account acc : [SELECT Id,ID_BN__c, SupplierQueueId__c FROM Account WHERE ID_BN__c IN :supplierIDBNSet]){
				accountIDQueueMap.put(acc.ID_BN__c, acc.SupplierQueueId__c);
			}

			for (Meter_Historical_Tracking__c mht : [SELECT Id, Historical_Tracking_Numerator__c, Customer_Contract__c, Meter__c
			                                         FROM Meter_Historical_Tracking__c
			                                         WHERE Meter__c IN :relevantMeterIds
													 AND Valid_Until__c = null
			                                         ORDER BY Historical_Tracking_Numerator__c DESC]){
				if (!histTrackNumMap.containsKey(mht.Meter__c)){
					histTrackNumMap.put(mht.Meter__c, mht.Historical_Tracking_Numerator__c);
					histTrackMap.put(mht.Meter__c, mht.Id);
					meterHistToUpdate.add(new Meter_Historical_Tracking__c(Id = mht.Id, Valid_Until__c = datetime.now()));
				}
			}

			try{
				for (Contract__c contr : newList){
					if (contr.HistoricalDistributor__c == System.Label.ID_IECIL || contr.HistoricalDistributor__c == null) {
						//CREATE NEW METER HISTORY AND UPDATE OLD METER HISTORY
						System.debug('********oldContractIds.contains(contr.Id): ' + oldContractIds.contains(contr.Id));
						System.debug('********contrToMeterIdsMap.containsKey(contr.Id): ' + contrToMeterIdsMap.containsKey(contr.Id));
						System.debug('********oldContractIds: ' + oldContractIds);
						System.debug('********contrToMeterIdsMap: ' + contrToMeterIdsMap);
						if (oldContractIds.contains(contr.Id) && contrToMeterIdsMap.containsKey(contr.Id)){
							for (Id meterId : contrToMeterIdsMap.get(contr.Id)){
								Meter_Historical_Tracking__c newMetHistTrack = createHistTrackToInsert(contr, contractFieldsMapping, meterId, meterMap, meterFieldsMapping, histTrackMap, histTrackNumMap,accountIDQueueMap);
								if (newMetHistTrack != null){
									System.debug('********newMetHistTrack: ' + newMetHistTrack);
									meterHistToInsert.add(newMetHistTrack);
								}
							}
						}
					}
				}
			} catch (Exception exp){
				Utils_Global_Functions.insertLogTrigger(exp.getMessage()+'\n' + exp.getStackTraceString(), TRiGGER_CLASS_NAME);
			}
		}

		if (meterHistToInsert.size() > 0){
			Utils_Global_Functions.dmlOnObjectListWithLog(meterHistToInsert, 'Meter_Historical_Tracking__c', 'insert', TRiGGER_CLASS_NAME, 'Trigger');
		}
		if (meterHistToUpdate.size() > 0){
			Utils_Global_Functions.dmlOnObjectListWithLog(meterHistToUpdate, 'Meter_Historical_Tracking__c', 'update', TRiGGER_CLASS_NAME, 'Trigger');
		}
	}

	private static Meter_Historical_Tracking__c createHistTrackToInsert(Contract__c contr, Map<String, String> contractFieldsMapping, Id meterId, Map<Id, Meter__c> meterMap, Map<String, String> meterFieldsMapping, Map<Id, Id> histTrackMap, Map<Id, Decimal> histTrackNumMap, Map<String, Id> accountIDQueueMap){
		Meter_Historical_Tracking__c newMetHistTrack = new Meter_Historical_Tracking__c();
			for (String contrField : contractFieldsMapping.keySet()){
				newMetHistTrack.put(contractFieldsMapping.get(contrField), contr.get(contrField));
			}
			for (String meterField : meterFieldsMapping.keySet()){
				newMetHistTrack.put(meterFieldsMapping.get(meterField), meterMap.get(meterId).get(meterField));
			}
			newMetHistTrack.Historical_Tracking_Numerator__c = histTrackNumMap?.get(meterId)+1;
			newMetHistTrack.Valid_From__c = datetime.now();
			newMetHistTrack.Edit_Type__c = 'Update';
			newMetHistTrack.Previous_Record__c = histTrackMap?.get(meterId);
			newMetHistTrack.Meter__c = meterId;
			newMetHistTrack.Customer_Contract__c = contr.Id;
			String queueID  = accountIDQueueMap.get(meterMap.get(meterId)?.Supplier_ID_BN__c);
			newMetHistTrack.OwnerId = queueID != null ? queueID : Label.PELE_Automation_ID;//accountIDQueueMap.get(meterMap.get(meterId).Supplier_ID_BN__c).SupplierQueueId__c;
			System.debug('********newMetHistTrack to insert: ' + newMetHistTrack);



		return newMetHistTrack;
	}

	// public static void rollup(Map<Id,sObject> triggerNewMap, Map<Id,sObject> triggerOldMap, Boolean isDelete){
    //     Map<Id,sObject> triggerMap = new Map<Id,sObject>(isDelete ? triggerOldMap : triggerNewMap);
    //     Set<String> parentObjIds = new Set<String>();
    //     System.debug('****parentObjIds  => '+parentObjIds);
        

    //     Map<String,List<Roll_Up_Summary_Settings__c>> mapRecord = new Map<String,List<Roll_Up_Summary_Settings__c>>();
    //     Id objId = isDelete ? triggerOldMap.values()[0].Id : triggerNewMap.values()[0].Id;
	// 	string objName = String.valueOf(objId.getSObjectType());
	// 	if(Test.isRunningTest()){
	// 		objName = 'Contract__c';
	// 	}
	// 	Id highPriorityJobId = Database.executeBatch(new RollUpSummaryParentBatch(objName));

	// }

	public static void createNewMeterHistory(List<Contract__c> newList,Map<Id,Contract__c> newContractMap, Map<Id, Contract__c> oldMap){

		//Maps & Lists
		Map<String,Meters_Features_and_Mobility_History__mdt> ChangeFieldsMobilityToMDTMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
		Map<String,Meters_Features_and_Mobility_History__mdt> ChangeFieldsFeatureToMDTMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
		Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>> featureMdtMap = new Map<String,Map<String,Meters_Features_and_Mobility_History__mdt>>();
		List<Meters_Features_and_Mobility_History__mdt> featureMdtRecordsLst = new List<Meters_Features_and_Mobility_History__mdt>();
		List<Meter_Mobility_History__c> meterMobilityToInsert = new List<Meter_Mobility_History__c>();
        List<Meter_Feature_History__c> newMeterFeatureLst = new List<Meter_Feature_History__c>();
		Map<String,Meters_Features_and_Mobility_History__mdt> mappingFieldsMobilityMap = new Map<String,Meters_Features_and_Mobility_History__mdt>();
		Map<String,String> mappingFieldsFeatureMap = new Map<String,String>();
		Map<Id,List<Meter__c>> metersByContractMap = new Map<Id,List<Meter__c>>();
		Set<String> featureNameToCreateSet = new Set<String>();
		Set<Id> changesContractIdsSet = new Set<Id>();
		
		// varibial 
		Meters_Features_and_Mobility_History__mdt meterHistoryMDT;
		String metersFields = '';
		String rangeType;
		String featureDuplicate;

		//Get IEC Supplier
		Supplier_in_Settlement__c supplierInSettlementIEC = MeterFeatureMobilityHistory.getSupplierInSettelmentDetails();

		List<Meters_Features_and_Mobility_History__mdt> meterHistoryMDTLst = [  SELECT Meter_Feature_History__c,Meter_Mobility_History__c, Meter_Mobility_History_Field_API__c ,
																					Check_if_IsChanged__c, Field_API__c, Approved_Mobility__c, Meter_Feature_History_Feature_Name__c,
																					Mobility__c, Meter_Feature_History_API_Field__c, Ongoing__c, Start_Date_Type__c , Object_API__c,
																					Is_End_Date__c , Is_SA__c, Is_Not_Start_Date__c
																					FROM Meters_Features_and_Mobility_History__mdt];
		for(Meters_Features_and_Mobility_History__mdt meterMDT : meterHistoryMDTLst){
			//get meter fields for 
			if(meterMDT.Object_API__c == 'Meter__c'){
				metersFields += meterMDT.Field_API__c+',';
			}
			if(meterMDT.Meter_Mobility_History__c ){
				mappingFieldsMobilityMap.put(meterMDT.Field_API__c,meterMDT);
				if(meterMDT.Object_API__c == 'Contract__c' && meterMDT.Check_if_IsChanged__c){
					ChangeFieldsMobilityToMDTMap.put(meterMDT.Field_API__c,meterMDT);
				}
			}
			if(meterMDT.Meter_Feature_History__c ){
				if(meterMDT.Object_API__c == 'Contract__c' && meterMDT.Check_if_IsChanged__c){
					ChangeFieldsFeatureToMDTMap.put(meterMDT.Field_API__c,meterMDT);
				}
				mappingFieldsFeatureMap.put(meterMDT.Field_API__c,meterMDT.Meter_Feature_History_API_Field__c);
				if(meterMDT.Meter_Feature_History_Feature_Name__c == null){
					featureMdtRecordsLst.add(meterMDT);
				}else{
					if(!featureMdtMap.containsKey(meterMDT.Meter_Feature_History_Feature_Name__c)){
						featureMdtMap.put(meterMDT.Meter_Feature_History_Feature_Name__c,new Map<String,Meters_Features_and_Mobility_History__mdt>());
					}
					if(meterMDT.Is_End_Date__c){
                        featureMdtMap.get(meterMDT.Meter_Feature_History_Feature_Name__c).put('End_Date',meterMDT);
                    }else{
                        featureMdtMap.get(meterMDT.Meter_Feature_History_Feature_Name__c).put(meterMDT.Meter_Feature_History_API_Field__c,meterMDT);
                    }
				}
			}

		}
		System.debug('***featureMdtRecordsLst ==> '+featureMdtRecordsLst);
		for(Contract__c newContr : newList){
			// TODO get only changed contract
			changesContractIdsSet.add(newContr.Id);
		}

		metersFields = metersFields.removeEnd(',');
		String meterQuery = 'SELECT HistoricalDistributor__c,Hanam_ID_Historical_Distributor__c,Status__c,'+ metersFields+' FROM Meter__c WHERE Customer_Contract__c IN: changesContractIdsSet';
		List<Meter__c> metersByContractLst = Database.query(meterQuery);
		for(Meter__c meterContr : metersByContractLst){
			if(!metersByContractMap.containsKey(meterContr.Customer_Contract__c)){
				metersByContractMap.put(meterContr.Customer_Contract__c,new List<Meter__c>());
			}
			metersByContractMap.get(meterContr.Customer_Contract__c).add(meterContr);
		}
		System.debug('***metersByContractMap ==> '+metersByContractMap);
		for(Contract__c newContr : newList){
			featureDuplicate = '';
			Contract__c oldContr = (Contract__c)oldMap.get(newContr.Id);
			//--1-- check mobility fields chamged and build history
			for(String fieldNameMob : ChangeFieldsMobilityToMDTMap.KeySet()){
				if(newContr.get(fieldNameMob) != oldContr.get(fieldNameMob)){
					// TODO better
					System.debug('***fieldNameMob => '+fieldNameMob);
					meterHistoryMDT = ChangeFieldsMobilityToMDTMap.get(fieldNameMob);
					System.debug('***meterHistoryMDT => '+meterHistoryMDT);
					rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
					System.debug('***rangeType => '+rangeType);
					String startDateType = meterHistoryMDT.Start_Date_Type__c;
					if(metersByContractMap.containsKey(newContr.Id)){
						for(Meter__c newMeter : metersByContractMap.get(newContr.Id)){
							if((!meterHistoryMDT.Approved_Mobility__c || (meterHistoryMDT.Approved_Mobility__c && newMeter.Future_Mobility_Date__c != null && newMeter.ID_BN_of_Future_Supplier__c != null) )){
								System.debug('***newMeter => '+newMeter);
								meterMobilityToInsert.add(MeterFeatureMobilityHistory.createUpdateRecord(newMeter,supplierInSettlementIEC,mappingFieldsMobilityMap,newContractMap,false,startDateType,rangeType));
							}
						}
					}
				}
				break;
			}
			//--2-- for on feature changes 
			for(String fieldNameFeature : ChangeFieldsFeatureToMDTMap.KeySet()){
				System.debug('***new ==> '+newContr.get(fieldNameFeature) );
				System.debug('***old ==> '+oldContr.get(fieldNameFeature));
				if(newContr.get(fieldNameFeature) != oldContr.get(fieldNameFeature)){
					meterHistoryMDT = ChangeFieldsFeatureToMDTMap.get(fieldNameFeature);
					if(!featureDuplicate.contains(meterHistoryMDT.Meter_Feature_History_Feature_Name__c + meterHistoryMDT.Is_End_Date__c)){
						featureDuplicate += meterHistoryMDT.Meter_Feature_History_Feature_Name__c + meterHistoryMDT.Is_End_Date__c;
						rangeType = MeterFeatureMobilityHistory.getRangeType(meterHistoryMDT);
						featureNameToCreateSet = new Set<String>{meterHistoryMDT.Meter_Feature_History_Feature_Name__c};
						String featueName = meterHistoryMDT.Meter_Feature_History_Feature_Name__c;
                        if(metersByContractMap.containsKey(newContr.Id)){
                            for(Meter__c newMeter : metersByContractMap.get(newContr.Id)){
								newMeterFeatureLst.add(MeterFeatureMobilityHistory.createMeterFeatureRecords(newMeter,featueName,rangeType,featureMdtRecordsLst,featureMdtMap,newContractMap,meterHistoryMDT,false));
							
                            }
						}
					}
				}
			}
		}
		System.debug('***meterMobilityToInsert ==> '+meterMobilityToInsert);
		if(!meterMobilityToInsert.isEmpty()){
			//TODO database...
			Utils_Global_Functions.dmlOnObjectList(meterMobilityToInsert,'Meter_Mobility_History__c','insert');
			//insert meterMobilityToInsert;
		}
		System.debug('***newMeterFeatureLst ==> '+newMeterFeatureLst);
		if(!newMeterFeatureLst.isEmpty()){
			//TODO database...
			Utils_Global_Functions.dmlOnObjectList(newMeterFeatureLst,'Meter_Feature_History__c','insert');
			//insert newMeterFeatureLst;
		}

	}

	public static void assginLastMobilityDateToMeter(List<Contract__c> newContractList, Map<Id, Contract__c> newContractMap, Map<Id, Contract__c> oldContractMap){
		
		System.debug('##newContractMap==> ' + newContractMap);
		System.debug('##oldContractMap==> ' + oldContractMap);
		Set<Id> updatedContractIdsSet = new Set<Id>();
		List<Meter__c> meterToUpdateList = new List<Meter__c>();
		Map<Id, Meter__c > relevantMeterIdToMeterMap = new Map<Id, Meter__c>();
		Map<Id, String > meterIdToReadTypeOnRPMMap = new Map<Id, String>();
		
		
		 // Check each contract for changes in specified fields
		for (Contract__c newContr : newContractList) {
			Contract__c oldContr = oldContractMap.get(newContr.Id);
			
			// Check for changes in all relevant fields
			if ((newContr.Last_Mobility_Date__c != oldContr.Last_Mobility_Date__c) ||
			(newContr.Supplier_License__c != oldContr.Supplier_License__c) ||
			(newContr.Future_Mobility_Date__c != oldContr.Future_Mobility_Date__c) ||
			(newContr.ID_BN_of_Future_Supplier__c != oldContr.ID_BN_of_Future_Supplier__c) ||
			(newContr.Future_End_Deal_Date__c != oldContr.Future_End_Deal_Date__c) ||
			(newContr.Actual_Last_Mobility_Date__c != oldContr.Actual_Last_Mobility_Date__c)) {
				updatedContractIdsSet.add(newContr.Id);
			}
		}

		if (!updatedContractIdsSet.isEmpty()) {
			System.debug('##updatedContractIdsSet==> ' + updatedContractIdsSet);
			//Get All Meters Related To Contract
			for(Meter__c relevantMeter : [SELECT Id, Customer_Contract__c, Meter_Last_Mobility_Date__c, Supplier_in_Settlement__c, PriorSupplierInSettlement__c, FutureMobilityDate__c, FutureSupplierIDBN__c, FutureEndDealDate__c, MeterActualLastMobilityDate__c,LastMeterReadTypeForMobilityCD__c, MeterReadType__c, LastMeterReadTypeForMobility__c
										  FROM Meter__c
										  WHERE Customer_Contract__c IN: updatedContractIdsSet 
										  AND Status__c != 'Removed/Replaced']){
				relevantMeterIdToMeterMap.put(relevantMeter.Id, relevantMeter);
			}

			if(!relevantMeterIdToMeterMap.isEmpty()){
				for (Request_Per_Meter__c rpm : [SELECT Id, Meter__c, Meter_Read_Type_After_Preliminary_Test__c FROM Request_Per_Meter__c WHERE Meter__c IN: relevantMeterIdToMeterMap.keySet()]){
					meterIdToReadTypeOnRPMMap.put(rpm.Meter__c, rpm.Meter_Read_Type_After_Preliminary_Test__c);
				}
				for (Meter__c meterByContract : relevantMeterIdToMeterMap.values()) {
					System.debug('##meterByContract==> ' + meterByContract);
					Contract__c relatedContract = newContractMap.get(meterByContract.Customer_Contract__c);
					Contract__c oldContract = oldContractMap.get(meterByContract.Customer_Contract__c);
					System.debug('##relatedContract==> ' + relatedContract);
					if(relatedContract.Supplier_License__c != null && oldContract.Supplier_License__c != relatedContract.Supplier_License__c){
						meterByContract.Supplier_in_Settlement__c = relatedContract.Supplier_License__c;
					}
					if(oldContract.Last_Mobility_Date__c != relatedContract.Last_Mobility_Date__c){
						meterByContract.Meter_Last_Mobility_Date__c = relatedContract.Last_Mobility_Date__c;
					}
					if(oldContract.Supplier_License__c != null && meterByContract.PriorSupplierInSettlement__c != oldContract.Supplier_License__c){
						meterByContract.PriorSupplierInSettlement__c = oldContract.Supplier_License__c;
					}
					if(oldContract.Future_Mobility_Date__c != relatedContract.Future_Mobility_Date__c){
						meterByContract.FutureMobilityDate__c = relatedContract.Future_Mobility_Date__c;
					}
					if(oldContract.ID_BN_of_Future_Supplier__c != relatedContract.ID_BN_of_Future_Supplier__c){
						meterByContract.FutureSupplierIDBN__c = relatedContract.ID_BN_of_Future_Supplier__c;
					}
					if(oldContract.Future_End_Deal_Date__c != relatedContract.Future_End_Deal_Date__c){
						meterByContract.FutureEndDealDate__c = relatedContract.Future_End_Deal_Date__c;
					}
					if(oldContract.Actual_Last_Mobility_Date__c != relatedContract.Actual_Last_Mobility_Date__c){
						meterByContract.MeterActualLastMobilityDate__c = relatedContract.Actual_Last_Mobility_Date__c;
					}
					if(meterByContract.LastMeterReadTypeForMobilityCD__c == null && meterByContract.LastMeterReadTypeForMobility__c == null){
						if(meterIdToReadTypeOnRPMMap.get(meterByContract.Id) != null && meterByContract.MeterReadType__c == null && meterIdToReadTypeOnRPMMap.get(meterByContract.Id) != '3'){
							meterByContract.LastMeterReadTypeForMobility__c = meterIdToReadTypeOnRPMMap.get(meterByContract.Id);
						}else if(meterByContract.MeterReadType__c != null && meterByContract.MeterReadType__c != '3'){
							meterByContract.LastMeterReadTypeForMobility__c = meterByContract.MeterReadType__c;
						}
						if(meterByContract.LastMeterReadTypeForMobility__c != null){
							if(relatedContract.Future_Mobility_Date__c > Date.today() || relatedContract.Future_Mobility_Date__c == null) {
								meterByContract.LastMeterReadTypeForMobilityCD__c = Date.today();  
							}else {
								meterByContract.LastMeterReadTypeForMobilityCD__c = relatedContract.Future_Mobility_Date__c;
							}
						}
					}
					meterToUpdateList.add(meterByContract);

				}
				System.debug('##meterToUpdateList==> ' + meterToUpdateList);
				Utils_Global_Functions.dmlOnObjectList(meterToUpdateList, 'Meter__c', 'update');
			}
		}
	}

	public static void clearFutureDates(List<Contract__c> newContractList, Map<Id,Contract__c> oldMap){
		if(oldMap != null){
			for(Contract__c newContr : newContractList){
				System.debug('##clearFutureDates==> ' + newContr.Last_Mobility_Date__c + ' ' + newContr.Supplier_License__c + ' ' + oldMap.get(newContr.Id).Supplier_License__c);
				if((newContr.Last_Mobility_Date__c != null) && (newContr.Supplier_License__c != oldMap.get(newContr.Id).Supplier_License__c)){
					if((newContr.Future_Mobility_Date__c != null) && (newContr.Future_Mobility_Date__c <= newContr.Last_Mobility_Date__c)){
						System.debug('##clearFutureDatesIf1==> ' + newContr.Last_Mobility_Date__c);
						newContr.Future_Mobility_Date__c = null;
						newContr.ID_BN_of_Future_Supplier__c = null;
					}
					if((newContr.Future_End_Deal_Date__c != null) && (newContr.Future_End_Deal_Date__c <= newContr.Last_Mobility_Date__c)){
						System.debug('##clearFutureDatesIf2==> ' + newContr.Last_Mobility_Date__c);
						newContr.Future_End_Deal_Date__c = null;
					}
				}
			}
		}
	}
    
	public static void updateCERangeNewContr(List<Contract__c> newContractList){
		Set <String> newContrNames = new Set <String>();
		Map <String, Contract__c> newContrNameToOldContrMap = new Map <String, Contract__c>();
        if(newContractList != null && !newContractList.isEmpty()){
			for(Contract__c newContr : newContractList){
			    newContrNames.add(newContr.Name);
		    }

		    for(Contract__c oldContr: [SELECT Id, Name, Old_Customer_Contract_Number__c, CustomerExchangeRangeEndDate__c 
		                           FROM Contract__c 
								   WHERE Old_Customer_Contract_Number__c IN :newContrNames]){
                 newContrNameToOldContrMap.put(oldContr.Old_Customer_Contract_Number__c, oldContr);
		    }
		    if(newContrNameToOldContrMap.size() > 0){
			   for(Contract__c newContr : newContractList){
			       if(newContrNameToOldContrMap.get(newContr.Name) != null){
				      newcontr.CERangeEndDateNewContract__c = newContrNameToOldContrMap.get(newContr.Name).CustomerExchangeRangeEndDate__c;
			    }
		      }
		    }
		}
		
		
	}
		
	
}