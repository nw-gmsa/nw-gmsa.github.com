// Patient Demographics: Octavia CHISLETT's address is updated (A31), and a duplicate record is merged into hers (A40).
//
// 1. Event notification: the feed from the FHIR Repository to the Dynamic Router, and on to the Content-Based Router.
//    A FHIR Message (MessageHeader + Patient) with no subscription information and no destination.
// 2. REST Hook channel: a Subscriptions R5 Backport notification Bundle (history), id-only.
// 3. Message channel: the notification Bundle, full-resource, carried in a FHIR Message.
//
// Compare IHE PIXm [ITI-104] (a conditional PUT of the Patient) and IHE PMIR [ITI-93] (a FHIR Message whose focus is a
// history Bundle). Topic: SubscriptionTopicPatientDemographics. The FHIR Repository base URL is a placeholder.

RuleSet: PatientDemographicsStatus(subscription, events)
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4"
* parameter[subscription].valueReference.reference = "https://fhir-repository.example.org/fhir/Subscription/{subscription}"
* parameter[topic].valueCanonical = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/patient-demographics"
* parameter[status].valueCode = #active
* parameter[type].valueCode = #event-notification
* parameter[eventsSinceSubscriptionStart].valueString = "{events}"
* parameter[notificationEvent]
  * part[eventNumber].valueString = "{events}"
  * part[eventTimestamp].valueInstant = "2025-03-04T09:15:00+00:00"
  * part[eventFocus].valueReference.reference = "https://fhir-repository.example.org/fhir/Patient/Patient-OctaviaCHISLETT-9449305552"

RuleSet: OctaviaFocus
* identifier.type = $v2-0203#NH
* identifier.system = $nhs-number
* identifier.value = "9449305552"
* display = "Octavia CHISLETT"

// The patient after the update: version 2, with her new address

Instance: PatientOctaviaCHISLETTAddressUpdated
InstanceOf: Patient
Usage: #inline
* id = "Patient-OctaviaCHISLETT-9449305552"
* meta.versionId = "2"
* meta.lastUpdated = "2025-03-04T09:15:00+00:00"
* identifier[nhsNumber]
  * use = #official
  * type = $v2-0203#NH
  * system = $nhs-number
  * value = "9449305552"
* identifier[MedicalRecordNumber]
  * type = $v2-0203#MR
  * system = "urn:oid:1.2.840.114350.1.13.611.3.7.5.737384.14"
  * value = "633"
  * assigner.identifier.system = $ods-code
  * assigner.identifier.value = "R0A"
* name.use = #official
* name.family = "CHISLETT"
* name.given = "Octavia"
* gender = #female
* birthDate = "2008-09-20"
* address.use = #home
* address.line = "12 NEW STREET"
* address.city = "EPSOM"
* address.district = "SURREY"
* address.postalCode = "KT19 0AA"

// 1. Event notification: address updated (A31)

Instance: MessageHeaderPatientUpdatedEvent
InstanceOf: EventNotification
Title: "Event Notification - Patient updated (A31)"
Description: "The event the RIE raises when a Patient in the FHIR Repository is updated (HL7 v2 ADT^A31 Update person information). It has no destination: the Dynamic Router adds the destinations from the subscriptions."
Usage: #example
* meta.lastUpdated = "2025-03-04T09:15:00+00:00"
* eventCoding = http://terminology.hl7.org/CodeSystem/v2-0003#A31 "ADT/ACK -  Update person information"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus[0].reference = "urn:uuid:7e2b5d9a-3f6c-4a18-b4e7-9d1c8a3f5e62"
* focus[0].type = "Patient"
* focus[0] insert OctaviaFocus

Instance: PatientUpdatedEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Patient updated (A31)"
Description: "The feed to the Dynamic Router, and from it to the Content-Based Router: an Event Message with the MessageHeader and the updated Patient in a single Bundle. Compare IHE PMIR [ITI-93], where the Patient is in a history Bundle, and IHE PIXm [ITI-104], where the Patient is sent by a conditional PUT."
Usage: #example
* insert MessageBundle("urn:uuid:d3f8a2c6-4e1b-4c97-a5d0-8b6e2f9c1a74", "2025-03-04T09:15:00+00:00")
* insert EntryDocument("urn:uuid:4a9c7e2b-8d1f-4b63-9e50-3c7a1d8f6b29", MessageHeaderPatientUpdatedEvent)
* insert EntryDocument("urn:uuid:7e2b5d9a-3f6c-4a18-b4e7-9d1c8a3f5e62", PatientOctaviaCHISLETTAddressUpdated)

// 2. REST Hook channel (id-only)

Instance: SubscriptionPatientDemographicsRestHook
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription
Title: "Subscription - Patient Demographics, REST Hook (id-only)"
Description: "A subscriber asks to be told, by REST Hook, when this patient's details change. The notification is id-only: the subscriber reads the Patient back from the FHIR Repository."
Usage: #example
* status = #active
* reason = "Changes to a patient's demographics"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/patient-demographics"
* criteria.extension[filterCriteria].valueString = "Patient?identifier=https://fhir.nhs.uk/Id/nhs-number|9449305552"
* channel.type = #rest-hook
* channel.endpoint = "https://subscriber.example.org/fhir/notification"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #id-only

Instance: PatientDemographicsRestHookStatus
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4
Usage: #inline
* insert PatientDemographicsStatus(SubscriptionPatientDemographicsRestHook, 2)

Instance: PatientUpdatedRestHookNotification
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4
Title: "Subscription Notification - REST Hook, Patient updated (A31), id-only"
Description: "The REST Hook notification POSTed to the subscriber's endpoint. A Subscriptions R5 Backport notification Bundle: the subscription status (Parameters) names the Patient as the event focus, and the subscriber reads it back."
Usage: #example
* type = #history
* timestamp = "2025-03-04T09:15:01+00:00"
* entry[subscriptionStatus]
  * fullUrl = "urn:uuid:9b1e4c73-5d2f-4a86-b3e9-1f7a8c5d2e40"
  * resource = PatientDemographicsRestHookStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionPatientDemographicsRestHook/$status"
  * response.status = "200"

// 3. Message channel (full-resource)

Instance: SubscriptionPatientDemographicsMessage
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription
Title: "Subscription - Patient Demographics, Message channel (full-resource)"
Description: "Manchester University NHS Foundation Trust's EPR (R0A) is told by FHIR Message when this patient's details change. The notification is full-resource: the Patient is in the message."
Usage: #example
* status = #active
* reason = "Changes to a patient's demographics, to the EPR"
* criteria = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/patient-demographics"
* criteria.extension[filterCriteria].valueString = "Patient?identifier=https://fhir.nhs.uk/Id/nhs-number|9449305552"
* channel.type = #message
* channel.endpoint = "https://epr.example.org/fhir"
* channel.payload = #application/fhir+json
* channel.payload.extension[content].valueCode = #full-resource

Instance: PatientDemographicsMessageStatus
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-status-r4
Usage: #inline
* insert PatientDemographicsStatus(SubscriptionPatientDemographicsMessage, 4)

Instance: PatientDemographicsMessageNotificationBundle
InstanceOf: http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4
Usage: #inline
* meta.profile[0] = "http://hl7.org/fhir/uv/subscriptions-backport/StructureDefinition/backport-subscription-notification-r4"
* type = #history
* timestamp = "2025-03-04T09:15:01+00:00"
* entry[0]
  * fullUrl = "urn:uuid:3c8f1a6d-2e7b-4d94-a5c0-8b1e6f4d9a27"
  * resource = PatientDemographicsMessageStatus
  * request.method = #GET
  * request.url = "https://fhir-repository.example.org/fhir/Subscription/SubscriptionPatientDemographicsMessage/$status"
  * response.status = "200"
* entry[1]
  * fullUrl = "https://fhir-repository.example.org/fhir/Patient/Patient-OctaviaCHISLETT-9449305552"
  * resource = PatientOctaviaCHISLETTAddressUpdated
  * request.method = #PUT
  * request.url = "Patient/Patient-OctaviaCHISLETT-9449305552"
  * response.status = "200"

Instance: MessageHeaderPatientDemographicsNotification
InstanceOf: http://hl7.org/fhir/StructureDefinition/MessageHeader
Title: "Message Header - Subscription Notification, Patient Demographics, Message channel"
Description: "The MessageHeader of a Patient Demographics Message channel notification to the Trust's EPR. Its focus is the Subscriptions R5 Backport notification Bundle, the second entry in the message. The same shape as IHE PMIR [ITI-93], with the subscription status added."
Usage: #example
* meta.lastUpdated = "2025-03-04T09:15:01+00:00"
* eventCoding = http://hl7.org/fhir/subscription-notification-type#event-notification "Event Notification"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* destination.receiver.identifier.system = $ods-code
* destination.receiver.identifier.value = "R0A"
* destination.receiver.display = "MANCHESTER UNIVERSITY NHS FOUNDATION TRUST"
* destination.endpoint = "https://epr.example.org/fhir"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus.reference = "urn:uuid:6a3d8f25-1c9e-4b7a-8d40-e5f2b6c9a137"

Instance: PatientUpdatedMessageNotification
InstanceOf: Bundle
Title: "Subscription Notification - Message channel, Patient updated (A31), full-resource"
Description: "The Message channel notification sent to the Trust's EPR using $process-message. A FHIR Message whose MessageHeader focus is the Subscriptions R5 Backport notification Bundle: the subscription status and the updated Patient."
Usage: #example
* insert MessageBundle("urn:uuid:2f7c9e14-6b8a-4d35-a0e2-9c4b1d7f3e68", "2025-03-04T09:15:01+00:00")
* insert EntryDocument("urn:uuid:5e9b3d71-4a2c-4f86-b1d7-0c6a8e2f4b93", MessageHeaderPatientDemographicsNotification)
* insert EntryDocument("urn:uuid:6a3d8f25-1c9e-4b7a-8d40-e5f2b6c9a137", PatientDemographicsMessageNotificationBundle)

// Merge (A40): a duplicate record, created at R0A with only a hospital number (MRN 633), is merged into Octavia
// CHISLETT's record. As in IHE PIXm and PMIR, the duplicate is made inactive with a replaced-by link to the survivor.

Instance: PatientDuplicateR0A633
InstanceOf: Patient
Title: "Patient - duplicate record, merged"
Description: "A duplicate record for Octavia CHISLETT, created with only a Manchester University NHS Foundation Trust hospital number (MRN 633) and no NHS Number. After the merge it is inactive, with a replaced-by link to the surviving patient, identified by NHS Number as in IHE PIXm [ITI-104]."
Usage: #example
* id = "Patient-Duplicate-R0A-633"
* meta.versionId = "2"
* meta.lastUpdated = "2025-03-05T14:20:00+00:00"
* identifier[MedicalRecordNumber]
  * type = $v2-0203#MR
  * system = "urn:oid:1.2.840.114350.1.13.611.3.7.5.737384.14"
  * value = "633"
  * assigner.identifier.system = $ods-code
  * assigner.identifier.value = "R0A"
* active = false
* name.use = #official
* name.family = "CHISLETT"
* name.given = "Octavia"
* gender = #female
* birthDate = "2008-09-20"
* link.type = #replaced-by
* link.other insert OctaviaFocus

Instance: MessageHeaderPatientMergeEvent
InstanceOf: EventNotification
Title: "Event Notification - Patient merged (A40)"
Description: "The event the RIE raises when a duplicate patient record is merged (HL7 v2 ADT^A40 Merge patient - patient identifier list). The focus is the surviving patient, by NHS Number, and the deprecated duplicate record, which is in the message."
Usage: #example
* meta.lastUpdated = "2025-03-05T14:20:00+00:00"
* eventCoding = http://terminology.hl7.org/CodeSystem/v2-0003#A40 "ADT/ACK - Merge patient - patient identifier list"
* sender.identifier.system = $ods-code
* sender.identifier.value = "699X0"
* sender.display = "NORTH WEST GLH"
* source.endpoint = "https://fhir.nwgenomics.nhs.uk/Endpoint/RIE"
* source.software = "RIE"
* focus[0].type = "Patient"
* focus[0] insert OctaviaFocus
* focus[1].reference = "urn:uuid:1d6a9c3e-7b4f-4e28-9a05-c3e8b2f7d146"
* focus[1].type = "Patient"
* focus[1].display = "Duplicate record (MRN 633), merged"

Instance: PatientMergeEventMessage
InstanceOf: BundleMessage
Title: "Bundle Message - Event Notification, Patient merged (A40)"
Description: "The feed to the Dynamic Router for a merge: the MessageHeader and the deprecated duplicate Patient (active false, replaced-by the surviving patient). Compare the IHE PMIR [ITI-93] merge, a PUT of the duplicate in a history Bundle."
Usage: #example
* insert MessageBundle("urn:uuid:8c4e2b9f-6d1a-4f73-b5e0-2a9d7c3f1e58", "2025-03-05T14:20:00+00:00")
* insert EntryDocument("urn:uuid:f2a7d5c1-9e3b-4a86-8d14-6b0c4e9a2f37", MessageHeaderPatientMergeEvent)
* insert EntryDocument("urn:uuid:1d6a9c3e-7b4f-4e28-9a05-c3e8b2f7d146", PatientDuplicateR0A633)
