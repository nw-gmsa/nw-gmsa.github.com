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
Description: "The Order Status topic: where a laboratory order is in the laboratory - accepted, rejected, cancelled, some results and complete. Each update is a change to the order's Task, the FHIR equivalent of the HL7 v2 order status update OSU^O51. A FHIR 4.3 (R4B) SubscriptionTopic, carried in R4 as a Basic resource with the R4B SubscriptionTopic cross-version extensions."
Usage: #definition
* id = "order-status"
* code = http://hl7.org/fhir/fhir-types#SubscriptionTopic
* code.text = "SubscriptionTopic: Order Status"
* identifier.system = "urn:ietf:rfc:3986"
* identifier.value = "https://fhir.nwgenomics.nhs.uk/SubscriptionTopic/order-status"
* created = "2026-12-20"

// Accepted, rejected, cancelled, complete: the Task status changes
* extension[$st-resourceTrigger][0]
  * extension[description].valueMarkdown = "The order is accepted, rejected, cancelled or completed by the laboratory: the `Task` status changes to accepted, rejected, cancelled or completed."
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"
  * extension[supportedInteraction][0].valueCode = #create
  * extension[supportedInteraction][1].valueCode = #update
  * extension[queryCriteria]
    * extension[current].valueString = "status=accepted,rejected,cancelled,completed"
    * extension[resultForCreate].valueCode = #test-passes
    * extension[resultForDelete].valueCode = #test-fails
    * extension[requireBoth].valueBoolean = false
  * extension[fhirPathCriteria].valueString = "(%previous.id.empty() or %previous.status != %current.status) and %current.status in ('accepted' | 'rejected' | 'cancelled' | 'completed')"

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

// The event, with its HL7 Table 0003 code
* extension[$st-eventTrigger][0]
  * extension[description].valueMarkdown = "An order status update: accepted, rejected, cancelled, some results or complete."
  * extension[event].valueCodeableConcept = http://terminology.hl7.org/CodeSystem/v2-0003#O51 "OSU – Order Status Update"
  * extension[resource].valueUri = "http://hl7.org/fhir/StructureDefinition/Task"

// What a subscriber can filter on
* insert TaskFilter(requester, The organisation that placed the order: a Trust's own orders.)
* insert TaskFilter(owner, The laboratory the order is with.)
* insert TaskFilter(patient, The patient the order is for.)
* insert TaskFilter(status, The order status - accepted\, rejected\, cancelled or completed.)

// What a full-resource notification carries: the Task, the order it fulfils and the patient
* extension[$st-notificationShape][0]
  * extension[resource].valueUri = "Task"
  * extension[include][0].valueString = "Task:focus"
  * extension[include][1].valueString = "Task:patient"
