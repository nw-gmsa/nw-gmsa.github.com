Profile:        Condition
// Was condition-eu-core: its Condition.code additional binding (eHDSIIllnessandDisorder) includes
// an ICD-10 code (I70.20) missing from the terminology server's ICD-10 version, so the value set
// can't be expanded and every Condition.code failed validation. A profile can't remove an
// inherited additional binding, so the parent is now base FHIR.
Parent:         http://hl7.org/fhir/StructureDefinition/Condition
Id:             Condition
Title:          "Condition"
Description:    """
`Patient Care`
"""

//* ^keyword[+] = #core "Core"
//* ^keyword[+] = #patientcare "Patient Care"


* identifier 0..* MS

* subject 1..1 MS
* subject only Reference(Patient)
* subject.identifier only NHSIdentifier

