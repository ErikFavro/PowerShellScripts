$CSVList = Import-Csv -path C:\Temp\MassCollectionCreation.csv

$LimitingCollection = "All Systems"
$RefreshType = "Periodic"
$QueryRuleBase = "select SMS_R_SYSTEM.ResourceID,SMS_R_SYSTEM.ResourceType,SMS_R_SYSTEM.Name,SMS_R_SYSTEM.SMSUniqueIdentifier,SMS_R_SYSTEM.ResourceDomainORWorkgroup,SMS_R_SYSTEM.Client from SMS_R_System where SMS_R_System.NetbiosName like"

$DefaultHour = 14
$DefaultMinutes = 00


$TimeArray = @(

[PSCustomObject]@{Value = "A"; Time = "0"}
[PSCustomObject]@{Value = "B"; Time = "5"}
[PSCustomObject]@{Value = "C"; Time = "10"}
[PSCustomObject]@{Value = "D"; Time = "15"}
[PSCustomObject]@{Value = "E"; Time = "20"}
[PSCustomObject]@{Value = "F"; Time = "25"}
[PSCustomObject]@{Value = "G"; Time = "30"}
[PSCustomObject]@{Value = "H"; Time = "35"}
[PSCustomObject]@{Value = "I"; Time = "40"}
[PSCustomObject]@{Value = "J"; Time = "45"}
[PSCustomObject]@{Value = "K"; Time = "50"}
[PSCustomObject]@{Value = "L"; Time = "55"}
[PSCustomObject]@{Value = "M"; Time = "60"}
[PSCustomObject]@{Value = "N"; Time = "65"}
[PSCustomObject]@{Value = "O"; Time = "70"}
[PSCustomObject]@{Value = "P"; Time = "75"}
[PSCustomObject]@{Value = "Q"; Time = "80"}
[PSCustomObject]@{Value = "R"; Time = "85"}
[PSCustomObject]@{Value = "S"; Time = "90"}
[PSCustomObject]@{Value = "T"; Time = "95"}
[PSCustomObject]@{Value = "U"; Time = "100"}
[PSCustomObject]@{Value = "V"; Time = "105"}
[PSCustomObject]@{Value = "W"; Time = "110"}
[PSCustomObject]@{Value = "X"; Time = "115"}
[PSCustomObject]@{Value = "Y"; Time = "120"}
[PSCustomObject]@{Value = "Z"; Time = "125"}

)

foreach($CurrentCollection in $CSVList) {

    foreach($CurrentCheck in $TimeArray){
        if ($CurrentCollection.NewCollectionName[0] -eq $CurrentCheck.Value){
            $TimetoSchedule = Get-Date $(Get-Date -Hour $DefaultHour -Minute $DefaultMinutes).AddMinutes($CurrentCheck.Time) -Format g
        }
    }
    
    $Schedule = New-CMSchedule -Start "$TimetoSchedule" -RecurInterval Days -RecurCount 1

    $NewCollection = $CurrentCollection.NewCollectionName + " " + $CurrentCollection.DeviceTypeFull
    
    $FinalQueryRule = $QueryRuleBase + " " + "`"" + $CurrentCollection.DeptAbbrev + "-" + $CurrentCollection.DeviceTypeAbbrev + "-" + "`""

    New-CMDeviceCollection -Name $NewCollection -LimitingCollectionName $LimitingCollection -RefreshSchedule $Schedule -RefreshType $RefreshType
    Add-CMDeviceCollectionQueryMembershipRule -CollectionName $NewCollection -QueryExpression $FinalQueryRule -RuleName $NewCollection

}