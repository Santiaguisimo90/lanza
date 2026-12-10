# Activa o renueva el plan de un cliente de Lanza (cobro por transferencia).
#   .\asignar-plan.ps1 -Correo cliente@correo.com -Plan ESTANDAR -Meses 1
#   .\asignar-plan.ps1 -Correo cliente@correo.com -Plan PRO -Meses 12
#   .\asignar-plan.ps1 -Correo cliente@correo.com -Plan PRO -SinVencimiento   (sin vencimiento: cuentas propias)
#   .\asignar-plan.ps1 -Correo cliente@correo.com -Quitar             (vuelve a la prueba/vencida)
# Si ya tenia plan vigente, los meses se suman a la fecha en que vence.
param(
  [Parameter(Mandatory = $true)][string]$Correo,
  [ValidateSet('ESTANDAR', 'PRO')][string]$Plan,
  [int]$Meses = 1,
  [switch]$SinVencimiento,
  [switch]$Quitar
)

if ($Correo -notmatch '^[^\s@'']+@[^\s@'']+\.[^\s@'']+$') { Write-Host 'Correo no valido.'; exit 1 }
if (-not $Quitar -and -not $Plan) { Write-Host 'Falta -Plan (ESTANDAR o PRO) o -Quitar.'; exit 1 }
if ($Meses -lt 1 -or $Meses -gt 36) { Write-Host '-Meses debe estar entre 1 y 36.'; exit 1 }

$tier = if ($Plan -eq 'PRO') { 'PRO' } else { 'STANDARD' }
$canales = if ($Plan -eq 'PRO') { 30 } else { 5 }

$orgSql = "select uo.""organizationId"" from ""UserOrganization"" uo join ""User"" u on u.id=uo.""userId"" where lower(u.email)=lower('$Correo') and u.""deletedAt"" is null and uo.role in ('SUPERADMIN','ADMIN') order by uo.""createdAt"" limit 1"
$orgId = (($orgSql | docker exec -i lanza-postgres psql -U lanza -d lanza -At) -join "").Trim()
if (-not $orgId) { Write-Host "No hay cuenta (ni espacio) con el correo $Correo."; exit 1 }

if ($Quitar) {
  "delete from ""Subscription"" where ""organizationId""='$orgId'" | docker exec -i lanza-postgres psql -U lanza -d lanza
  Write-Host 'Plan quitado.'; exit 0
}

if ($SinVencimiento) { $hasta = 'null' }
else {
  $hasta = "greatest(now(), coalesce((select ""cancelAt"" from ""Subscription"" where ""organizationId""='$orgId'), now())) + interval '$Meses month'"
}
$sql = @"
insert into "Subscription" (id, "organizationId", "subscriptionTier", provider, period, "totalChannels", "cancelAt", "createdAt", "updatedAt")
values (gen_random_uuid()::text, '$orgId', '$tier', 'manual', 'MONTHLY', $canales, $hasta, now(), now())
on conflict ("organizationId") do update set "subscriptionTier"='$tier', provider='manual', "totalChannels"=$canales, "cancelAt"=excluded."cancelAt", "deletedAt"=null, "updatedAt"=now()
returning "subscriptionTier", "totalChannels", "cancelAt" at time zone 'America/Guayaquil' as "vence (hora de Ecuador)";
"@
$sql | docker exec -i lanza-postgres psql -U lanza -d lanza
