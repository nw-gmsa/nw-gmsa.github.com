Instance:   PatientEncounterManagement
InstanceOf: PlanDefinition
Title:      "Admissions, Transfers and Discharges (IHE PAM Patient Encounter Management)"
Usage:      #definition

* name = "PatientEncounterManagement"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
Admissions, transfers and discharges are recorded on the central PAS or EPR, and distributed to the
systems that need them, as IHE Patient Administration Management (PAM) Patient Encounter Management
(ITI-31). The PAS or EPR, as Patient Encounter Supplier, signals each event: admit (A01), transfer
(A02) and discharge (A03). Each Patient Encounter Consumer persists the encounter in its own
repository: the other hospital systems always, and the GP system and social care when they are on the
patient's pathway. Outside the hospital the events go through a regional or national service rather
than ITI-31 itself; which one is still to be confirmed.
"""
* purpose = "A process model pattern: how a patient's admission, transfers and discharge reach every system on the patient's pathway."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Patient Administration Management (PAM)"
* relatedArtifact[=].url = "https://profiles.ihe.net/ITI/TF/Volume1/ch-14.html"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "HL7 Table 0003 Event Type"
* relatedArtifact[=].url = "https://terminology.hl7.org/CodeSystem-v2-0003.html"

* action[+].id = "admit"
* action[=].title = "Admit the patient"
* action[=].description = "The patient is admitted, and the PAS or EPR persists the encounter (the hospital spell)."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "PAS or EPR (Patient Encounter Supplier)"

* action[+].id = "transfer"
* action[=].title = "Transfer the patient"
* action[=].description = "The patient moves ward or bed, or to another care setting within the hospital."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "PAS or EPR (Patient Encounter Supplier)"
* action[=].relatedAction[+].actionId = "admit"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "discharge"
* action[=].title = "Discharge the patient"
* action[=].description = "The patient is discharged, and the encounter ends. The discharge summary is a document, sent separately."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "PAS or EPR (Patient Encounter Supplier)"
* action[=].relatedAction[+].actionId = "admit"
* action[=].relatedAction[=].relationship = #after-end
* action[=].relatedAction[+].actionId = "transfer"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "hospital-systems"
* action[=].title = "Update the local encounter"
* action[=].description = "Each hospital system, such as the LIMS, RIS, pharmacy and bed management, persists the encounter, so orders and results carry the right spell and location."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Hospital systems (Patient Encounter Consumers)"
* action[=].relatedAction[+].actionId = "discharge"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "gp-system"
* action[=].title = "Admission and discharge noted"
* action[=].description = "If the GP practice is on the patient's pathway, the GP system records that the patient has been admitted and discharged."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "GP system (Patient Encounter Consumer)"
* action[=].relatedAction[+].actionId = "discharge"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "social-care"
* action[=].title = "Admission and discharge noted"
* action[=].description = "If social care is on the patient's pathway, for example arranging care for discharge, the social care system records the admission and discharge."
* action[=].requiredBehavior = #could
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Social care (Patient Encounter Consumer)"
* action[=].relatedAction[+].actionId = "discharge"
* action[=].relatedAction[=].relationship = #after-end

// Signals (Chapter 9). A signal an action emits is its HL7 Table 0003 event (action.code); a named-event
// trigger is a signal an action waits for. Each system keeps the encounter in its own repository, as
// action.output Encounter
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A01
* action[0].code[=].text = "Admit/visit notification"
* action[0].output[+].type = #Encounter
* action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A02
* action[1].code[=].text = "Transfer a patient"
* action[1].output[+].type = #Encounter
* action[2].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A03
* action[2].code[=].text = "Discharge/end visit"
* action[2].output[+].type = #Encounter
* action[3].trigger[+].type = #named-event
* action[3].trigger[=].name = "A01 Admit/visit notification"
* action[3].trigger[+].type = #named-event
* action[3].trigger[=].name = "A02 Transfer a patient"
* action[3].trigger[+].type = #named-event
* action[3].trigger[=].name = "A03 Discharge/end visit"
* action[3].output[+].type = #Encounter
* action[4].trigger[+].type = #named-event
* action[4].trigger[=].name = "A01 Admit/visit notification"
* action[4].trigger[+].type = #named-event
* action[4].trigger[=].name = "A03 Discharge/end visit"
* action[4].output[+].type = #Encounter
* action[5].trigger[+].type = #named-event
* action[5].trigger[=].name = "A01 Admit/visit notification"
* action[5].trigger[+].type = #named-event
* action[5].trigger[=].name = "A03 Discharge/end visit"
* action[5].output[+].type = #Encounter
