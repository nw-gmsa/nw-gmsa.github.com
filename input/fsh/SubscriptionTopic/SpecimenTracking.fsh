// The topic is a FHIR 4.3 (R4B) SubscriptionTopic carried in R4 as a Basic resource. The triggers, filters and notification
// shape use the R4B SubscriptionTopic cross-version extensions (hl7.fhir.uv.xver-r4b.r4). The topic's canonical url is
// Basic.identifier (Subscription.criteria refers to it) and its date is Basic.created. The xver profile-SubscriptionTopic
// isn't claimed: it puts url, title, date, description and status in artifact-* extensions, which the current
// extensions package doesn't allow on Basic.

Alias: $st-resourceTrigger = http://hl7.org/fhir/4.3/StructureDefinition/extension-SubscriptionTopic.resourceTrigger
Alias: $st-eventTrigger = http://hl7.org/fhir/4.3/StructureDefinition/extension-SubscriptionTopic.eventTrigger
Alias: $st-canFilterBy = http://hl7.org/fhir/4.3/StructureDefinition/extension-SubscriptionTopic.canFilterBy
Alias: $st-notificationShape = http://hl7.org/fhir/4.3/StructureDefinition/extension-SubscriptionTopic.notificationShape

RuleSet: SpecimenEventTrigger(code, display, description)
* extension[$st-eventTrigger][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[event].valueCodeableConcept = http://terminology.hl7.org/CodeSystem/v2-0003#{code} "{display}"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Specimen"

RuleSet: SpecimenFilter(parameter, description)
* extension[$st-canFilterBy][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[resource].valueUri = "Specimen"
  * extension[filterParameter].valueString = "{parameter}"

Instance: SubscriptionTopicSpecimenTracking
InstanceOf: Basic
Title: "SubscriptionTopic - Specimen Tracking"
Description: "The Specimen Tracking topic: the IHE Specimen Event Tracking (SET) events for a specimen's journey to the laboratory - departed (S41), arrived (S42), accepted (S43) and rejected (S44). A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource with the R4B SubscriptionTopic cross-version extensions."
Usage: #definition
* id = "specimen-tracking"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* code.text = "SubscriptionTopic: Specimen Tracking"
* identifier.system = "urn:ietf:rfc:3986"
* identifier.value = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/specimen-tracking"
* created = "2026-12-20"

// S43 / S44: the Specimen status changes to available or unsatisfactory
* extension[$st-resourceTrigger][0]
  * extension[description].valueMarkdown = "A specimen is accepted (`S43`: status available) or rejected (`S44`: status unsatisfactory) by laboratory reception."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Specimen"
  * extension[supportedInteraction][0].valueCode = #create
  * extension[supportedInteraction][1].valueCode = #update
  * extension[queryCriteria]
    * extension[previous].valueString = "status:not=available,unsatisfactory"
    * extension[resultForCreate].valueCode = #test-passes
    * extension[current].valueString = "status=available,unsatisfactory"
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = true
  * extension[fhirPathCriteria].valueString = "(%previous.id.empty() or %previous.status != %current.status) and (%current.status = 'available' or %current.status = 'unsatisfactory')"

// The events, with their HL7 Table 0003 codes
* insert SpecimenEventTrigger(S41, Specimen Departed, The specimen has left a handover point - hospital dispatch\, courier or hub. Raised from an IHE SET LAB-40 message.)
* insert SpecimenEventTrigger(S42, Specimen Arrived, The specimen has arrived at laboratory reception. Raised from an IHE SET LAB-40 message.)
* insert SpecimenEventTrigger(S43, Specimen Accepted, Laboratory reception has accepted the specimen - the Specimen status is available.)
* insert SpecimenEventTrigger(S44, Specimen Rejected, Laboratory reception has rejected the specimen - the Specimen status is unsatisfactory.)

// What a subscriber can filter on
* insert SpecimenFilter(patient, The patient the specimen is from.)
* insert SpecimenFilter(status, The specimen status - available for accepted\, unsatisfactory for rejected.)
* insert SpecimenFilter(type, The kind of specimen\, such as whole blood.)

// What a full-resource notification carries
* extension[$st-notificationShape][0]
  * extension[resource].valueUri = "Specimen"
  * extension[include][0].valueString = "Specimen:patient"
