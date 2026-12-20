// Specimen Tracking SubscriptionTopic. R4 has no SubscriptionTopic resource, so the topic is the FHIR 4.3 (R4B)
// SubscriptionTopic carried in R4 as a Basic resource, using the cross-version profile
// http://hl7.org/fhir/4.3/StructureDefinition/profile-SubscriptionTopic (hl7.fhir.uv.xver-r4b.r4).
// Subscriptions (FHIR Subscriptions R5 Backport IG) refer to it by its url, in Subscription.criteria.

RuleSet: SpecimenEventTrigger(code, display, description)
* extension[eventTrigger][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[event].valueCodeableConcept = http://terminology.hl7.org/CodeSystem/v2-0003#{code} "{display}"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Specimen"

RuleSet: SpecimenFilter(parameter, description)
* extension[canFilterBy][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[resource].valueUri = "Specimen"
  * extension[filterParameter].valueString = "{parameter}"

Instance: SubscriptionTopicSpecimenTracking
InstanceOf: http://hl7.org/fhir/4.3/StructureDefinition/profile-SubscriptionTopic
Title: "SubscriptionTopic - Specimen Tracking"
Description: "The Specimen Tracking topic: the IHE Specimen Event Tracking (SET) events for a specimen's journey to the laboratory - departed (S41), arrived (S42), accepted (S43) and rejected (S44). A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource."
Usage: #definition
* id = "specimen-tracking"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* modifierExtension[status].valueCode = #draft
* extension[url].valueUri = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/specimen-tracking"
* extension[title].valueString = "Specimen Tracking"
* extension[date].valueDateTime = "2026-12-20"
* extension[description].valueMarkdown = """
Where a specimen is on its journey from the patient to the laboratory, and whether the laboratory has accepted it. The
updates are the [IHE Specimen Event Tracking (SET)](https://wiki.ihe.net/index.php/Specimen_Event_Tracking) events
(HL7 Table 0003), as in the [Specimen Event Tracking](PlanDefinition-SpecimenEventTracking.html) process.

Accepted and rejected are changes to the `Specimen` in the FHIR Repository. Departed and arrived are not: `Specimen`
has no status for where a specimen is, so they are raised from the IHE SET `LAB-40` message that reports them.
"""

// S43 / S44: the Specimen status changes to available or unsatisfactory
* extension[resourceTrigger][0]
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
* extension[notificationShape][0]
  * extension[resource].valueUri = "Specimen"
  * extension[include][0].valueString = "Specimen:patient"
