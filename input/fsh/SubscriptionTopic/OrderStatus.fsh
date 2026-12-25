// The topic is a FHIR 4.3 (R4B) SubscriptionTopic carried in R4 as a Basic resource. The triggers, filters and notification
// shape use the R4B SubscriptionTopic cross-version extensions (hl7.fhir.uv.xver-r4b.r4). The topic's canonical url is
// Basic.identifier (Subscription.criteria refers to it) and its date is Basic.created. The xver profile-SubscriptionTopic
// isn't claimed: it puts url, title, date, description and status in artifact-* extensions, which the current
// extensions package doesn't allow on Basic.

RuleSet: TaskFilter(parameter, description)
* extension[$st-canFilterBy][+]
  * extension[description].valueMarkdown = "{description}"
  * extension[resource].valueUri = "Task"
  * extension[filterParameter].valueString = "{parameter}"

Instance: SubscriptionTopicOrderStatus
InstanceOf: Basic
Title: "SubscriptionTopic - Order Status"
Description: "The Order Status topic: where a laboratory order is in the laboratory - accepted, rejected, cancelled, some results and complete. Each update is a change to the order's Task, the FHIR equivalent of the HL7 v2 order status update OSU^O51, raised as the HL7 Clinical Order Workflows event order-update. A specimen accepted or rejected for the order is also a Task update (the Specimen in Task.input), raised with the Specimen Tracking event. A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource with the R4B SubscriptionTopic cross-version extensions."
Usage: #definition
* id = "order-status"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* code.text = "SubscriptionTopic: Order Status"
* identifier.system = "urn:ietf:rfc:3986"
* identifier.value = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* created = "2026-12-20"

// Accepted, rejected, cancelled, complete: the Task status changes
* extension[$st-resourceTrigger][0]
  * extension[description].valueMarkdown = "The order is accepted, rejected, failed, cancelled or completed by the laboratory: the `Task` status changes to accepted, rejected, failed (for example the specimen is unsuitable), cancelled or completed."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #create
  * extension[supportedInteraction][1].valueCode = #update
  * extension[queryCriteria]
    * extension[current].valueString = "status=accepted,rejected,failed,cancelled,completed"
    * extension[resultForCreate].valueCode = #test-passes
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = false
  * extension[fhirPathCriteria].valueString = "(%previous.id.empty() or %previous.status != %current.status) and %current.status in ('accepted' | 'rejected' | 'failed' | 'cancelled' | 'completed')"

// Some results: the Task business status changes to interim-report
* extension[$st-resourceTrigger][1]
  * extension[description].valueMarkdown = "Some results are available (`ORC-5` = `A`): the `Task` business status changes to interim-report."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #update
  * extension[queryCriteria]
    * extension[current].valueString = "business-status=https://fhir.nwgenomics.nhs.uk/CodeSystem/referral-workflow-status|interim-report"
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = false
  * extension[fhirPathCriteria].valueString = "%current.businessStatus.coding.where(system = 'https://fhir.nwgenomics.nhs.uk/CodeSystem/referral-workflow-status' and code = 'interim-report').exists() and %previous.businessStatus.coding.where(code = 'interim-report').empty()"

// Specimen accepted or rejected for the order: a Specimen is added to the Task's inputs (CoW), raised with the
// Specimen Tracking event (S43, S44)
* extension[$st-resourceTrigger][2]
  * extension[description].valueMarkdown = "A specimen for the order is accepted or rejected by the laboratory: a `Specimen` is added to the `Task` inputs. Raised with the Specimen Tracking event (`S43`, `S44`), whose focus is the Specimen."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #update
  * extension[fhirPathCriteria].valueString = "%current.input.where(type.coding.where(code = 'specimen').exists()).count() > %previous.input.where(type.coding.where(code = 'specimen').exists()).count()"

// The event: the CoW order-update, as the focus is the Task; HL7 v2 OSU^O51 is its HL7 v2 equivalent
* extension[$st-eventTrigger][0]
  * extension[description].valueMarkdown = "An order status update: accepted, specimen accepted or rejected, rejected, cancelled, some results or complete."
  * extension[event].valueCodeableConcept.coding[0] = http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event#order-update "The message is an update to an existing order"
  * extension[event].valueCodeableConcept.coding[1] = http://terminology.hl7.org/CodeSystem/v2-0003#O51 "OSU – Order Status Update"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"

// What a subscriber can filter on
* insert TaskFilter(requester, The organisation that placed the order: a Trust's own orders.)
* insert TaskFilter(owner, The laboratory the order is with.)
* insert TaskFilter(patient, The patient the order is for.)
* insert TaskFilter(status, The order status - accepted\, rejected\, failed\, cancelled or completed.)

// What a full-resource notification carries: the Task, the order it fulfils and the patient
* extension[$st-notificationShape][0]
  * extension[resource].valueUri = "Task"
  * extension[include][0].valueString = "Task:focus"
  * extension[include][1].valueString = "Task:patient"
