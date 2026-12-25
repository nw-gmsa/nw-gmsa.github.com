// Specimen Tracking: S44 Specimen rejected, and the Task event raised with it.
//
// The laboratory finds the specimen unsuitable (too little DNA extracted). Two events are raised, one for each
// resource that changed (see Event Notification and Subscription, A specimen event and a Task event):
// 1. The Specimen event: focus the Specimen, status unsatisfactory, HL7 v2 S44.
// 2. The Task event: focus the order's Task, failed, with the Specimen as an output, CoW order-update. This follows
//    the HL7 Clinical Order Workflows specimen rejected example (ex5).

Instance: SpecimenRejected
InstanceOf: Specimen
Title: "Specimen - rejected (S44)"
Description: "Whole blood specimen for Octavia CHISLETT, received by the North West GLH laboratory and rejected as unsuitable: too little DNA was extracted for testing (IHE SET `S44` Specimen rejected)."
Usage: #example
* meta.versionId = "4"
* meta.lastUpdated = "2025-02-05T10:00:00+00:00"
* identifier[PlacerSpecimenNumber]
  * value = "25GEN-029GN00001"
  * system = "http://www.acme.org/specimen/Beaker"
  * type = $v2-0203#PLAC
  * assigner.identifier.system = $ods-code
  * assigner.identifier.value = "R0A"
* accessionIdentifier.type = $v2-0203#ACSN
* accessionIdentifier.value = "1001166717"
* accessionIdentifier.system = "http://www.example.org/specimen/accession"
* accessionIdentifier.assigner.identifier.system = $ods-code
* accessionIdentifier.assigner.identifier.value = "699X0"
* status = #unsatisfactory
* subject.reference = "Patient/Patient-OctaviaCHISLETT-9449305552"
* subject.display = "Octavia CHISLETT"
* subject.identifier
  * system = $nhs-number
  * value = "9449305552"
* collection.collectedDateTime = "2025-01-29T10:37:26+00:00"
* receivedTime = "2025-02-01T10:37:26+00:00"
* type = $sct#258580003 "Whole blood specimen"
* condition.text = "Insufficient DNA extracted for testing"

// 1. The Specimen event (S44)

Instance: MessageHeaderSpecimenRejectedEvent
InstanceOf: EventNotification
Title: "Event Notification - Specimen rejected (S44)"
Description: "The event the RIE raises when the Specimen in the FHIR Repository changes to unsatisfactory (IHE SET `S44` Specimen rejected). It has no destination: the Dynamic Router adds the destinations from the subscriptions."
Usage: #example
* meta.lastUpdated = "2025-02-05T10:00:00+00:00"
* eventCoding = http://terminology.hl7.org/CodeSystem/v2-0003#S44 "Specimen Rejected"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:6d2a9e4b-8c1f-4b73-a5e0-3f7c1d9b2e68"
* focus.type = "Specimen"

Instance: SpecimenRejectedEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Specimen rejected (S44)"
Description: "The Specimen event for a rejected specimen: the MessageHeader and the Specimen (status unsatisfactory). Raised with the Task event, as the order's Task is updated too."
Usage: #example
* insert MessageBundle("urn:uuid:2f7b4c9e-5a1d-4e86-b3c0-8d6e1a2f9b47", "2025-02-05T10:00:00+00:00")
* insert EntryDocument("urn:uuid:a1e6c3d8-9b2f-4a75-8d04-6e3b7f1c5a92", MessageHeaderSpecimenRejectedEvent)
* insert EntryDocument("urn:uuid:6d2a9e4b-8c1f-4b73-a5e0-3f7c1d9b2e68", SpecimenRejected)

// 2. The Task event (order-update): the order's Task fails, with the Specimen as an output

Instance: TaskGenomicOrderSpecimenRejected
InstanceOf: Task
Title: "Task Genomic Test - specimen unsuitable, failed"
Description: "The order's Task when the North West GLH rejects the specimen as unsuitable (IHE SET `S44`): `failed`, business status `specimen-unsuitable`, reason `sample-unsuitable`, with the Specimen as an output, as in the HL7 Clinical Order Workflows specimen rejected example. A new specimen and order are needed."
Usage: #example
* insert GenomicOrderStatusTask
* status = #failed
* businessStatus = ReferralWorkflowStatus#specimen-unsuitable
* statusReason = ReferralStatusReason#sample-unsuitable
* statusReason.text = "Insufficient DNA extracted from the sample. Please send a new blood sample with a new order."
* lastModified = "2025-02-05T10:00:00+00:00"
* input[specimen].type = TaskInputOutputParameterType#specimen
* input[specimen].valueReference.reference = "Specimen/SpecimenRejected"
* input[specimen].valueReference.type = "Specimen"
* output[specimen].type = TaskInputOutputParameterType#specimen
* output[specimen].valueReference.reference = "Specimen/SpecimenRejected"
* output[specimen].valueReference.type = "Specimen"
* output[specimen].valueReference.identifier.type = $v2-0203#PLAC
* output[specimen].valueReference.identifier.system = "http://www.acme.org/specimen/Beaker"
* output[specimen].valueReference.identifier.value = "25GEN-029GN00001"
* output[specimen].valueReference.identifier.assigner.identifier.system = $ods-code
* output[specimen].valueReference.identifier.assigner.identifier.value = "R0A"

Instance: MessageHeaderOrderSpecimenRejectedEvent
InstanceOf: EventNotification
Title: "Event Notification - Order updated, specimen rejected (order-update)"
Description: "The second event for a specimen rejected: the order's Task changed to failed, so the event is the HL7 Clinical Order Workflows `order-update`, with the Task as focus. Raised with the `S44` Specimen event."
Usage: #example
* meta.lastUpdated = "2025-02-05T10:00:00+00:00"
* eventCoding = http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event#order-update "The message is an update to an existing order"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:8b3e5f1a-2c7d-4d96-9e40-b1a6c8f3d527"
* focus.type = "Task"

Instance: OrderSpecimenRejectedEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Order updated, specimen rejected (order-update)"
Description: "The Task event raised with the Specimen rejected (`S44`) event: the MessageHeader and the order's Task, failed, with the Specimen as an output."
Usage: #example
* insert MessageBundle("urn:uuid:4c9d1e7b-6f3a-4b85-a2d0-9e5f8b1c7a36", "2025-02-05T10:00:00+00:00")
* insert EntryDocument("urn:uuid:e7a2b5d9-3c8f-4e61-b9d4-2a6f0c8e1b53", MessageHeaderOrderSpecimenRejectedEvent)
* insert EntryDocument("urn:uuid:8b3e5f1a-2c7d-4d96-9e40-b1a6c8f3d527", TaskGenomicOrderSpecimenRejected)
