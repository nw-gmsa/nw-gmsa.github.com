// Patient Demographics SubscriptionTopic: a patient is added, updated, merged or deleted. A FHIR 4.3 (R4B)
// SubscriptionTopic carried in R4 as a Basic resource (see SpecimenTracking.fsh). The events are the HL7 v2 ADT
// person events (HL7 Table 0003), as in IHE PIXm [ITI-104] and IHE PMIR [ITI-93] for create, update, merge and delete.

RuleSet: PatientEventTrigger(code, display, description)
* extension[$st-eventTrigger][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[event].valueCodeableConcept = http://terminology.hl7.org/CodeSystem/v2-0003#{code} "{display}"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Patient"

RuleSet: PatientFilter(parameter, description)
* extension[$st-canFilterBy][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[resource].valueUri = "Patient"
  * extension[filterParameter].valueString = "{parameter}"

Instance: SubscriptionTopicPatientDemographics
InstanceOf: Basic
Title: "SubscriptionTopic - Patient Demographics"
Description: "The Patient Demographics topic: a patient is added (A28), updated (A31), merged (A40) or deleted (A29) in the FHIR Repository. A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource with the R4B SubscriptionTopic cross-version extensions."
Usage: #definition
* id = "patient-demographics"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* code.text = "SubscriptionTopic: Patient Demographics"
* identifier.system = "urn:ietf:rfc:3986"
* identifier.value = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/patient-demographics"
* created = "2026-12-20"

// Any change to a Patient: the event code says what kind of change it was
* extension[$st-resourceTrigger][0]
  * extension[description].valueMarkdown = "A `Patient` is created, updated or deleted. A merge is an update to the duplicate record: `active` false and a `replaced-by` link to the surviving patient."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Patient"
  * extension[supportedInteraction][0].valueCode = #create
  * extension[supportedInteraction][1].valueCode = #update
  * extension[supportedInteraction][2].valueCode = #delete

// The events, with their HL7 Table 0003 codes
* insert PatientEventTrigger(A28, ADT/ACK -  Add person information, A new patient is added.)
* insert PatientEventTrigger(A31, ADT/ACK -  Update person information, A patient's details are updated\, such as a new address.)
* insert PatientEventTrigger(A40, ADT/ACK - Merge patient - patient identifier list, A duplicate patient record is merged into the surviving patient: the duplicate is made inactive with a replaced-by link.)
* insert PatientEventTrigger(A29, ADT/ACK -  Delete person information, A patient record is deleted.)

// What a subscriber can filter on
* insert PatientFilter(identifier, A patient identifier\, such as the NHS Number.)
* insert PatientFilter(organization, The organisation that manages the patient record.)
* insert PatientFilter(general-practitioner, The patient's GP or GP practice.)

// What a full-resource notification carries
* extension[$st-notificationShape][0]
  * extension[resource].valueUri = "Patient"
