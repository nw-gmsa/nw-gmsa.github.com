Instance: Patient-Cherupara
InstanceOf: Patient
Title: "Patient - Deviprasad Cherupara NHS Number: 9730146950"
Description: """
Test Patient (a GP Connect test patient) - acute myeloid leukaemia treated at The Clatterbridge Cancer Centre, then a stem cell transplant: the Chimerism Monitoring scenario's patient
"""
Usage: #example

* active = true
* identifier[0].use = #official
* identifier[0].type = $v2-0203#NH
* identifier[0].system = $nhs-number
* identifier[0].value = "9730146950"

* identifier[1].type = $v2-0203#MR
* identifier[1].value = "CB07314695"
* identifier[1].assigner.identifier.system = $ods-code
* identifier[1].assigner.identifier.value = "REN"

* identifier[2].type = $v2-0203#MR
* identifier[2].value = "REM7314695"
* identifier[2].assigner.identifier.system = $ods-code
* identifier[2].assigner.identifier.value = "REM"

* name.use = #official
* name.family = "CHERUPARA"
* name.given = "Deviprasad"

* birthDate = "2000-12-30"

* address[+]
  * use = #home
  * type = #both
  * line[+] = "STANLEY HOUSE"
  * line[+] = "KIRKLINTON"
  * city = "CARLISLE"
  * postalCode = "CA6 6DZ"

* gender = #male
