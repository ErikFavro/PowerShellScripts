#Create a CSV with the below 4 top categories
#Name things Shared (S), Workstations (W), Labs (L), etc to match our naming standards
#Although I could have done an array for this I felt it wasn't hard to just add that and extend Excel cells
#
#
#NewCollectionName	DeptAbbrev	DeviceTypeFull	DeviceTypeAbbrev
#Chemistry	        CHEM	    Shared	        S
#BIOLOGY	        BIOL	    Shared	        S

$CSVList = Import-Csv -path C:\Temp\MassCollectionCreation.csv

#Default Collection Name.  Set to whatever but on average we use All Sytems
$LimitingCollection = "All Systems"

#How often we update collection
$RefreshType = "Periodic"

#Base query for netbios name
$QueryRuleBase = "select SMS_R_SYSTEM.ResourceID,SMS_R_SYSTEM.ResourceType,SMS_R_SYSTEM.Name,SMS_R_SYSTEM.SMSUniqueIdentifier,SMS_R_SYSTEM.ResourceDomainORWorkgroup,SMS_R_SYSTEM.Client from SMS_R_System where SMS_R_System.NetbiosName like"

#Alter the hours.  We currently for "non-lab" do 2:00 PM while Labs are 12:00 AM
$DefaultHour = 14
$DefaultMinutes = 00

#Stagger all letters of the alphabet 5 minutes after above time based on the first letter of the name of the department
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

    #Create a schedule based off the name of the department / collection
    foreach($CurrentCheck in $TimeArray){
        if ($CurrentCollection.NewCollectionName[0] -eq $CurrentCheck.Value){
            $TimetoSchedule = Get-Date $(Get-Date -Hour $DefaultHour -Minute $DefaultMinutes).AddMinutes($CurrentCheck.Time) -Format g
        }
    }
    
    #Create the schedule for ingestion in to the collection creation
    $Schedule = New-CMSchedule -Start "$TimetoSchedule" -RecurInterval Days -RecurCount 1

    #Collection creation name for ease of not needing so many back ticks later.
    $NewCollection = $CurrentCollection.NewCollectionName + " " + $CurrentCollection.DeviceTypeFull
    
    #Create Query
    $FinalQueryRule = $QueryRuleBase + " " + "`"" + $CurrentCollection.DeptAbbrev + "-" + $CurrentCollection.DeviceTypeAbbrev + "-%" + "`""

    #Generate New OU to create
    $NewOUPath = "OU=" + $CurrentCollection.DeviceTypeFull + ",OU=Managed,DC=univ,DC=dir,DC=wwu,DC=edu"
    $OUPathTest = "OU=" + $CurrentCollection.NewCollectionName + "," + "OU=" + $CurrentCollection.DeviceTypeFull + ",OU=Managed,DC=univ,DC=dir,DC=wwu,DC=edu"


    #Send it.  Create the collections and OU then make the membership rule
    if (!(Get-CMDeviceCollection -Name $NewCollection)){
        New-CMDeviceCollection -Name $NewCollection -LimitingCollectionName $LimitingCollection -RefreshSchedule $Schedule -RefreshType $RefreshType
        Add-CMDeviceCollectionQueryMembershipRule -CollectionName $NewCollection -QueryExpression $FinalQueryRule -RuleName $NewCollection
    }
    else{
        Write-Host -ForegroundColor Yellow "$NewCollection Collection already exists"
    }
    
    if (!(Test-Path "AD:\$OUPathTest")){
        New-ADOrganizationalUnit -Name $CurrentCollection.NewCollectionName -Path $NewOUCreate -Confirm:$false
        Write-Host $CurrentCollection.NewCollectionName
        write-host $NewOUCreate
    }
    else{
        Write-Host -ForegroundColor Yellow $CurrentCollection.NewCollectionName "OU" "already exists"
    }

}