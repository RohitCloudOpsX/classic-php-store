[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$InstanceId,

    [string]$Region = "us-east-1",

    [string]$AutoScalingGroupName = "terraform-dd7db6f3da472538683f9a6404"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command aws -ErrorAction SilentlyContinue)) {
    throw "AWS CLI was not found. Install and configure AWS CLI first."
}

if (-not $InstanceId) {
    $instancesJson = aws ssm describe-instance-information `
        --region $Region `
        --filters "Key=PingStatus,Values=Online" `
        --output json

    if ($LASTEXITCODE -ne 0) {
        throw "Could not list online SSM managed instances in region $Region. Check AWS credentials and permissions."
    }

    $managedInstances = ($instancesJson | ConvertFrom-Json).InstanceInformationList

    if ($AutoScalingGroupName) {
        $asgJson = aws autoscaling describe-auto-scaling-groups `
            --region $Region `
            --auto-scaling-group-names $AutoScalingGroupName `
            --output json

        if ($LASTEXITCODE -ne 0) {
            throw "Could not look up Auto Scaling group '$AutoScalingGroupName'."
        }

        $asg = ($asgJson | ConvertFrom-Json).AutoScalingGroups | Select-Object -First 1
        if (-not $asg) {
            throw "Auto Scaling group '$AutoScalingGroupName' was not found. Pass -AutoScalingGroupName '' to select any online managed instance."
        }

        $onlineIds = @($managedInstances | ForEach-Object { $_.InstanceId })
        $candidates = @($asg.Instances | Where-Object {
            $_.LifecycleState -eq "InService" -and $_.HealthStatus -eq "Healthy" -and $onlineIds -contains $_.InstanceId
        })
    }
    else {
        $candidates = @($managedInstances)
    }

    if ($candidates.Count -eq 0) {
        throw "No online SSM-managed instances were found. Check the SSM Agent, instance role, and outbound connectivity, then retry."
    }

    $selected = $candidates | Get-Random
    $InstanceId = $selected.InstanceId
    Write-Host "Connecting to $InstanceId in $Region using Systems Manager Session Manager..."
}

aws ssm start-session --target $InstanceId --region $Region
if ($LASTEXITCODE -ne 0) {
    throw "Session Manager connection failed for $InstanceId. Confirm it is online in SSM and your IAM identity can start sessions."
}
