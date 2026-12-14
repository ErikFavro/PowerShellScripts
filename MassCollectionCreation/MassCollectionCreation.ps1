#Collection Name, query collection name for 1st letter for timing of updating?, Collection timing based on name, query expression

$Schedule = New-CMSchedule -Start "03/13/2017 4:00 PM" -RecurInterval Days -RecurCount 1

$NewCollectionName = "CENV Shared"

New-CMDeviceCollection -Name $NewCollectionName -LimitingCollectionName "All Systems" -RefreshSchedule $Schedule -RefreshType Periodic

Add-CMDeviceCollectionQueryMembershipRule -CollectionName $NewCollectionName -QueryExpression "select SMS_R_SYSTEM.ResourceID,SMS_R_SYSTEM.ResourceType,SMS_R_SYSTEM.Name,SMS_R_SYSTEM.SMSUniqueIdentifier,SMS_R_SYSTEM.ResourceDomainORWorkgroup,SMS_R_SYSTEM.Client from SMS_R_System where SMS_R_System.NetbiosName like `"CENV-S-%`"" -RuleName "CENV Shared"