Instance:   PatientIdentityFeed
InstanceOf: PlanDefinition
Title:      "Patient Demographics Update (IHE PIX)"
Usage:      #definition

* name = "PatientIdentityFeed"
* status = #draft
* experimental = false
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#workflow-definition "Workflow Definition"
* description = """
A patient is registered, or their demographics are updated, on the hospital PAS or EPR, and the change
is signalled to the other hospital systems, as IHE Patient Identifier Cross-referencing (PIX). The PAS
or EPR, as Patient Identity Source, sends a Patient Identity Feed (ITI-8) to the PIX Manager (a master
patient index, or the integration engine): register (A04), update (A08) or merge (A40). The PIX Manager
cross-references the patient's identifiers across systems and tells each PIX Consumer, such as the
LIMS, RIS or pharmacy system, with a PIX Update Notification (ITI-10, A31). Using the IHE PIXm and
PMIR actor names, the PIX Manager writes the cross-reference to the Patient Identifier Cross-reference
Manager, and each other system keeps the patient in its own Patient Identity Registry. A consumer can also ask the PIX Manager for a patient's
identifiers (PIX Query, ITI-9). In IHE Patient Administration Management (PAM) the same events are A28
(add person) and A31 (update person), on ITI-30.
"""
* purpose = "A process model pattern: how patient identity and demographics reach every hospital system that holds the patient."
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "IHE Patient Identifier Cross-referencing (PIX)"
* relatedArtifact[=].url = "https://profiles.ihe.net/ITI/TF/Volume1/ch-5.html"
* relatedArtifact[+].type = #documentation
* relatedArtifact[=].label = "HL7 Table 0003 Event Type"
* relatedArtifact[=].url = "https://terminology.hl7.org/CodeSystem-v2-0003.html"

* action[+].id = "update-patient"
* action[=].title = "Register or update the patient"
* action[=].description = "The PAS or EPR registers the patient, updates their demographics, or merges two records, and persists the patient. Each change is signalled as a Patient Identity Feed (ITI-8)."
* action[=].participant[+].type = #practitioner
* action[=].participant[=].role.text = "PAS or EPR (Patient Identity Source)"

* action[+].id = "cross-reference"
* action[=].title = "Cross-reference the identifiers"
* action[=].description = "The PIX Manager links the patient's identifiers across the hospital's systems, such as the PAS number, the NHS Number and each system's local identifier, and writes the cross-reference to the Patient Identifier Cross-reference Manager."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "PIX Manager (master patient index or integration engine)"
* action[=].relatedAction[+].actionId = "update-patient"
* action[=].relatedAction[=].relationship = #after-end

* action[+].id = "update-local-patient"
* action[=].title = "Update the local patient"
* action[=].description = "Each PIX Consumer, such as the LIMS, RIS or pharmacy system, updates the patient in its own repository. A consumer can also query the PIX Manager for the patient's identifiers (ITI-9)."
* action[=].participant[+].type = #device
* action[=].participant[=].role.text = "Hospital systems (PIX Consumers: LIMS, RIS, pharmacy)"
* action[=].relatedAction[+].actionId = "cross-reference"
* action[=].relatedAction[=].relationship = #after-end

// Signals (Chapter 9). A signal an action emits is its HL7 Table 0003 event (action.code); a named-event
// trigger is a signal an action waits for. Each system keeps the patient, as action.output Patient: the
// PIX Manager in the Patient Identifier Cross-reference Manager, the others in a Patient Identity Registry
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A04
* action[0].code[=].text = "Register a patient"
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A08
* action[0].code[=].text = "Update patient information"
* action[0].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A40
* action[0].code[=].text = "Merge patient"
* action[0].output[+].type = #Patient
* action[1].trigger[+].type = #named-event
* action[1].trigger[=].name = "A04 Register a patient"
* action[1].trigger[+].type = #named-event
* action[1].trigger[=].name = "A08 Update patient information"
* action[1].trigger[+].type = #named-event
* action[1].trigger[=].name = "A40 Merge patient"
* action[1].code[+] = http://terminology.hl7.org/CodeSystem/v2-0003#A31
* action[1].code[=].text = "Update person information"
* action[1].output[+].type = #Patient
* action[2].trigger[+].type = #named-event
* action[2].trigger[=].name = "A31 Update person information"
* action[2].output[+].type = #Patient
