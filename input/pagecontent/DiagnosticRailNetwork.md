<div class="alert alert-info" role="alert">
This page is published from Chapter 1: Building a Diagnostic Rail Network of the Diagnostics Interoperability Handbook, which goes on to the detail of each part of the network.
Edit the handbook, not this page.
</div>

An analogy anyone can follow: diagnostic orders, specimens and reports as trains, wagons and stations
on a regional rail network. The rest of this guide gives the detail behind each part of it.

### What Victorian railways can teach the NHS about joining up genomic testing

#### A railway hotel and an idea

I'm spending a Christmas break at the Midland Hotel in Manchester. The Midland Railway built it in 1903, opposite Manchester Central station, at the northern end of its line to London St Pancras. The walls are covered in railway memorabilia: posters, maps, timetables.

The longer I looked at the old network maps, the more they looked like the diagrams we draw at work. Victorian railways and NHS genomic testing turn out to face the same problem: how do you get many independent organisations to run one service?

The timing is apt. In May 1826, Parliament approved the Liverpool and Manchester Railway, and work began that year. When it opened in 1830, it was the world's first inter-city passenger railway, and its Manchester terminus at Liverpool Road, now part of the Science and Industry Museum, is a short walk from the hotel. Two hundred years on, we're about to go live with our own Liverpool to Manchester line: genomic test orders and reports passing electronically between the labs in the two cities.

#### Why a railway?

Most NHS data sharing is still built point to point. A hospital needs results from a lab, so the two organisations build a link between their systems. Then another pair builds another link, and another. Each link works, but together they don't add up to much: every new connection starts from scratch, and nobody can see the whole picture.

Imagine building a railway that way: a separate line between every pair of towns, each with its own track width, tickets and timetable. That's not far from how Britain's railways began, and it didn't last.

This article is about looking at the NHS as a system rather than a collection of connections. That's systems thinking: understanding how the parts work together, not just how each part works on its own.

A railway is a useful way to explain that, because everyone already understands it as a system. You don't need to know how a locomotive works to know that trains need the same track, junctions need signals, stations need announcements, and passengers need to know when their train has been cancelled. Each of those has an equivalent in how diagnostic data moves around the NHS, and that's what the rest of this article walks through.

My examples come from genomic testing, because that's where I work. But the same principles apply to pathology and imaging, and to clinical referrals between organisations. Anywhere an order or a referral leaves one organisation and a report or a response comes back, the same track, signals and announcements are needed.

#### Genomic testing is already a rail network

Some genomic tests need expensive, specialist equipment, so it doesn't make sense for every region to run every test. Instead, one lab does a test for a whole area. Some tests for the entire North of England are done in Manchester, and others in Leeds.

Within each region, NHS Trusts don't send orders straight to whichever lab runs the test. They send them to a central regional hub, which forwards each order to the right lab.

Draw that out and you get a rail map: local lines from hospitals, junctions at the regional hubs, and a main line between the specialist labs.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="genomic_rail_network_map.svg" alt="The Northern Genomic Rail Network"/>
<br clear="all"/>
<p class="figureTitle">The Northern Genomic Rail Network</p>

*NHS Trusts send orders along local lines to their regional hub. The hubs route them along the main line to the lab that runs the test.*

> **See also:** [Process Models: NW Genomics, the regional service behind this network](ProcessModels.html#nw-genomics)

#### The gauge problem

Railways only work because everyone follows the same basic rules. In Britain, trains run on the left, and the rails are the same distance apart everywhere. That distance is the gauge. Without it, a train from one company can't run on another company's track.

In health data, our equivalent shared rule is HL7 v2, the messaging standard most hospital and laboratory systems use for orders and results. The trouble is that each organisation uses it slightly differently. A field one hospital fills in, another leaves blank. A code one lab expects, another system never sends. These differences are often small, but small differences are enough to stop a message being processed.

The railways had exactly this problem. In 1844, a broad-gauge line from Bristol met a narrow-gauge line from Birmingham at Gloucester. Every passenger, parcel and load of freight had to be unloaded from one train and carried onto another. Newspapers mocked it in cartoons.

Today we call it "bespoke mapping". Every time a message crosses from one organisation to another, someone builds and maintains a translation. It's the same changeover at Gloucester, just in software.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="hl7v2_break_of_gauge.svg" alt="HL7 v2 differences as a break of gauge"/>
<br clear="all"/>
<p class="figureTitle">HL7 v2 differences as a break of gauge</p>

> **See also:** [Process Models: no national standard for diagnostics](ProcessModels.html#no-national-standard-for-diagnostics)

#### How the railways fixed it

What struck me most is who fixed the problem first. It wasn't Parliament.

In 1842 the railway companies themselves set up the Railway Clearing House. Before it, a passenger travelling across several companies' lines needed a separate ticket for each. The Clearing House let one company sell a through ticket for the whole journey and then split the fare fairly between the companies that carried the passenger. Over the following decades it also agreed common standards across the industry: a shared classification of goods, and standard signalling and telegraph codes across the 120 or so companies operating before the First World War.

Parliament came later. The Gauge Act of 1846 made the narrow gauge the standard for new lines, and even then the last broad-gauge track wasn't converted until 1892.

The lesson for us is that the operators agreed the shared rules among themselves first. Legislation followed, and the full change took decades.

#### Steam, diesel and electric

There's a second part to the analogy that matters just as much. Railways separated the track from the locomotive. Once the gauge was agreed, it didn't matter whether a train was pulled by steam, diesel or electric power: they all ran on the same rails, under the same signals, to the same timetable.

Health data standards work the same way. HL7 v2 is our diesel: the workhorse that runs almost everywhere. FHIR is electric: modern and efficient, but only where the wires are up. And CSV files are steam: old, but still perfectly capable of hauling a load.

The point is that the gauge isn't the message format. The gauge is what we agree underneath it: which codes we use (SNOMED CT for specimen types, for example), how we identify patients and orders, and how messages are routed. Agree those, and the format becomes a choice of locomotive.

Genomics shows this clearly. A genomic test report is one thing clinically, but it already exists in several formats: as openEHR archetypes and templates, as the HL7 FHIR Genomics Reporting guide, and as HL7 v2 laboratory results messages. These aren't competing standards so much as different locomotives for the same load. What matters is that the content they carry means the same thing.

So most of the real standards work isn't choosing a format. It's agreeing the content, once:

- **A diagnostic core:** what every order, specimen and report must contain, shared by pathology and genomics. This doesn't need to be invented. The HL7 Europe Laboratory Report and HL7 Europe Core guides already define it, and both are designed for the European Health Data Space.
- **NHS data elements on top:** NHS Number, organisation codes, the National Genomic Test Directory, and the other things the NHS needs that Europe doesn't.

Define that once, and apply it to every format the data travels in. That's the approach we've taken in the North West: our requirements are written once in the NW Genomics implementation guide, which builds on the HL7 Europe guides, and then applied to HL7 v2, FHIR and the other formats we exchange.

So if one part of the journey is electrified and uses FHIR, we can swap to diesel and HL7 v2 for the next stretch without unloading the wagons. The payload, the patient, the specimen and the test, arrives intact. Railways have always changed locomotives where the wires ended, and today's bi-mode trains switch between electric and diesel power on the same journey. An integration engine does the same for data.

Results are wagons too. A genetic variant, or the diagnostic implication drawn from it, is labelled with codes: SNOMED CT for some results, LOINC for others. In genomics, LOINC is the usual label. A variant carried by HL7 v2 or by FHIR uses the same LOINC codes, so it means the same thing whichever locomotive pulls it.

The network deliberately says nothing about how a result is stored when it arrives. That's the yard's business: an SQL database, an openEHR repository, or something else. But the codes still help at the yard. If the yard uses openEHR, the archetype for that result is bound to the same LOINC codes, so the wagon is shunted into the right siding without anyone needing to know how it was carried.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="result_wagon_loinc.svg" alt="The result wagon"/>
<br clear="all"/>
<p class="figureTitle">The result wagon</p>

There's one more set of standards to bring in, and it comes from before the wagon is even loaded. Genomic results start life in an analysis pipeline, and the bioinformatics world has its own standards from the Global Alliance for Genomics and Health (GA4GH). The Variant Call Format (VCF) holds the variants a pipeline finds. The Variation Representation Specification (VRS) describes variants precisely and consistently. Phenopackets bring together a patient's phenotype, diagnoses and variants in one package.

In railway terms, that's the colliery or the mill: where the freight is produced, in whatever form suits the people producing it. Coal comes out of the pit in its own form, then gets loaded into standard wagons to travel on the network. In the same way, the variants that come out of a GA4GH-based pipeline are loaded into HL7 v2 or FHIR, with their LOINC labels, for the journey to the clinician. Mappings between the two already exist; Phenopackets, for example, has its own FHIR implementation guide.

So GA4GH and HL7 aren't rivals either. One shapes the freight at the pit; the other carries it across the network.

That also means no one has to wait for the whole network to be electrified. A hospital that only sends HL7 v2, or even CSV, can still join.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="data_train_locomotive_swap.svg" alt="Change the locomotive, keep the wagons"/>
<br clear="all"/>
<p class="figureTitle">Change the locomotive, keep the wagons</p>

*A data train leaves a FHIR stretch, changes to an HL7 v2 locomotive at the integration engine and carries on with the same wagons. Where neither is available, CSV still hauls the load.*

> **See also:** [Diagnostic Integration Patterns: the Message Translator](exchange.html#2-message-translator-any-format-in-the-regional-standard-out) · [Diagnostic Integration Patterns: the Canonical Data Model](exchange.html#6-canonical-data-model-the-reason-the-other-patterns-stay-simple)

#### One line, or a network?

Everything so far, the gauge, the locomotives and the wagons, is enough for a single line. Two organisations can agree between themselves how their HL7 v2 or FHIR messages will look, and the trains run. That's how most NHS interfaces are built: one connection at a time.

It stops working as the network grows. Early railways ran on local time: Bristol's clocks were about ten minutes behind London's. On a single line that didn't matter much. Once trains ran through junctions between companies, the timetables, the connections and safe signalling all needed the same clock. The Great Western Railway adopted London time in 1840, and in 1847 the Railway Clearing House recommended that every railway do the same. Parliament didn't make it the legal time until 1880.

The rules that made a network work weren't about any one locomotive. They were about how trains are run between companies: one clock, common signals, through timetables, and an agreed way to hand a train over at a junction.

Health data has the same layer. HL7 v2 and FHIR define the message: what a train looks like. On their own, they don't define how a network of hospitals and labs works together: who places an order, who accepts or rejects it, how a report finds its way back to the order that asked for it, and what happens when the work is passed on to another lab.

That's what IHE profiles do. IHE Laboratory Testing Workflow (LTW) defines the actors, the transactions between them and the identifiers that close each loop, for pathology and genomics. IHE Radiology's Scheduled Workflow (SWF.b) does the same for imaging. The two follow the same pattern, so one way of working covers all three.

A single connection can get by without them. A network can't. And because IHE LTW is built on HL7 v2, and its model carries over into FHIR, adopting it doesn't mean choosing a locomotive. It's part of the gauge.

> **See also:** [Process Models: a process model, mapped to IHE LTW](ProcessModels.html#a-process-model-mapped-to-ihe-ltw) · [Process Models: the interaction models already matched](ProcessModels.html#several-closed-related-loops)

#### Which station takes which train

Not every station could take every train. A small country station might handle passengers but not livestock. A goods yard might have a crane strong enough for timber but not for heavy machinery. So the Railway Clearing House published a handbook of stations: every station, junction and siding in the country, with the traffic each one could accept and the maximum power of its crane. Before a load was sent, a clerk could check that the station at the other end could take it.

Labs are the same. Each Genomic Laboratory Hub, and each lab system (LIMS) within it, only accepts certain tests. One test is run in Manchester, another in Leeds. In some areas a particular test goes to a particular lab system. And the answer changes, as services are reorganised or when a lab is under pressure. The National Genomic Test Directory tells us which tests exist and who is eligible for them. The network also needs to know which lab, today, will accept a given test from a given hospital.

So the network needs its own handbook of stations: a directory service. For each lab and each lab system, it records which tests it accepts, for which areas, and how to reach it. Again, this doesn't need inventing. FHIR already describes organisations, locations, the services they offer and how to connect to them, and IHE Mobile Care Services Discovery (mCSD) defines how to look them up. NHS organisation codes already come from a national directory, the Organisation Data Service.

A directory doesn't just answer questions. It can do the routing too. A signal box sets the points for each train from its destination, so it reaches the right platform without the driver having to choose. A regional hub can do the same: read the test code and where the order came from, look it up in the directory, and send the order to the right lab system automatically. The hospital doesn't need to know which lab runs which test this month. It just sends the order to the hub.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="directory_services_routing.svg" alt="Which station takes which train"/>
<br clear="all"/>
<p class="figureTitle">Which station takes which train</p>

*Two hospitals order the same test. The hub looks up the test code and where each order came from, and sets the route: one to Liverpool, one to Manchester. The test assignments are examples.*

That also makes changes easier. When a test moves to another lab, or a lab can't take work for a while, the directory is updated once, and new orders follow the new route without every hospital changing its systems.

> **See also:** [Diagnostic Integration Patterns: the Content-Based Router](exchange.html#3-content-based-router-one-inbound-channel-many-destinations)

#### A new station, or a train that no longer stops

The handbook of stations only helps while it's up to date. A new station opens, or a train stops calling at a station it used to serve. How does every other company find out?

One answer is a central office that everyone reports to and everyone asks. The Railway Clearing House was one, and from 1841 Bradshaw's monthly guide collected every company's timetable in one book. That works while there is one office everyone agrees to use. Our network doesn't have one: each region runs its own hub, on its own servers, run by its own organisation, and there is no national register of which hospital or lab each hub serves.

The other answer is to pass the word along the line. Picture each company printing a numbered notice whenever its own timetable changes. Wherever its line meets a neighbour's, the neighbour's staff collect the latest notices, and not only that company's: every notice they hold from anyone else, too. A notice with a higher number replaces the old one. After a few exchanges every company knows about the change, even companies whose lines never meet the one that made it, and no central office was involved.

Computer scientists call this a [gossip protocol](https://en.wikipedia.org/wiki/Gossip_protocol), after the way a rumour spreads through an office. It is how some of the largest databases, such as Amazon's Dynamo and Apache Cassandra, keep thousands of servers in step with no master server in charge.

On our network, each regional hub is the only author of its own entries in the handbook: which hospitals it delivers reports to, which labs take its orders, and whether each connection is running. It publishes them as one numbered set. Every few minutes each hub asks its neighbours over the line between them, "which sets do you hold, and what number is each?", and fetches any that is newer than its own copy.

- **Which line serves this station?** London North Thames GLH doesn't run a regional hub: its hospitals order through NHS England's Genomic Order Management Service, the national ticket office. We think Great Ormond Street Hospital (GOSH) is one of its stations, but today we only have our own hand-written copy of North Thames's timetable, and nobody tells us when it changes. If NHS England answers the same question, from its directory (Care Directory Services) or by joining in the gossip, one hub reads North Thames's timetable, prints it as a notice under its own seal, and the gossip carries it to everyone else. Then every hub knows for certain which line serves GOSH, and hears within minutes if that changes.
- **A new station is served.** A hospital in North East and Yorkshire starts receiving genomic reports electronically. The Leeds hub adds it, and its set goes up a number. Within minutes the North West hub has the new set, and its network map shows the hospital as reachable over the Transpennine link.
- **A train no longer stops.** A lab system is taken offline for an upgrade, so its hub suspends the connection to it. The hub's next set says so, and every other hub knows that orders for that lab will wait in the sidings, rather than finding out when results fail to arrive.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="gossip_notices.svg" alt="A new station, or a train that no longer stops"/>
<br clear="all"/>
<p class="figureTitle">A new station, or a train that no longer stops</p>

*North Thames has no hub of its own: the North West hub reads its timetable from NHS England and seals the notice, and NE&Y gets it passed on. NE&Y's own notice tells everyone about a new station and a train that no longer stops. The hospitals, the lab system and the notice numbers are examples.*

The notice doesn't reach everyone at once. It travels one exchange at a time, and each hub passes on what it has just learned:

<img style="float:none;display:block;max-width:100%;padding:3px;" src="gossip_spread.svg" alt="How a notice spreads along the line"/>
<br clear="all"/>
<p class="figureTitle">How a notice spreads along the line</p>

*The North West asks its neighbour NE&Y which numbers it holds, sees No. 18 is newer than its own copy, and fetches it. A few minutes later another region's hub asks the North West and gets the same notice, still under NE&Y's seal, although its line never meets NE&Y's. The regions and the notice numbers are examples.*

Three rules keep the gossip trustworthy:

- **Only the owner prints its own notices.** A hub never changes another region's entries. It passes them on exactly as it received them.
- **Every notice carries its owner's seal.** Each set is digitally signed by the hub that made it, so a hub that passes it on can't alter it, and a forged notice is thrown away.
- **Silence is news.** A hub reconfirms its set every few minutes, even when nothing has changed. If a region's confirmations stop arriving, the others know that its hub, or every line to it, is down.

A notice changes what everyone knows, not where the trains go. Each company still sets its own signals: routing rules are still reviewed and agreed. Gossip makes sure every hub is reading the same timetable.

> **See also:** [Diagnostic Integration Patterns: Gossip](exchange.html#17-gossip-every-engine-learns-every-route) · [Endpoint Gossip [$gossip]](EndpointGossip.html) · [Test Directory, Annex A: sharing Endpoints between RIEs (gossip)](https://github.com/nw-gmsa/nw-gmsa-use-cases/blob/main/TestDirectory-AnnexA-EndpointGossip.md)

#### Tracking the wagons

Messages aren't the only thing moving. Genomic testing depends on physical specimens travelling between hospitals, hubs and labs, and knowing where a specimen is matters as much as the order that goes with it.

The railways had this problem too. A wagon owned by one company could end up on another company's line, and someone had to know where it was. The Railway Clearing House employed number takers who stood at junctions across the country, recording the number of every wagon that passed. That data went back to London so the companies could settle up.

For specimens, we don't need to invent our own system, or even stay within health standards. Logistics already has one: GS1, the organisation behind the barcodes used across retail and supply chains. The NHS already uses GS1 standards through its Scan4Safety programme to identify patients, products and places, including Global Location Numbers for sites and departments. A Scan4Safety case study describes Leeds Teaching Hospitals using barcode scanning to track tissue samples so they stop getting lost.

The same approach can follow a specimen from hospital to hub to lab: a barcode on each sample and shipment, a standard identifier for each location, and a scan at every handover, like a number taker at each junction. GS1 also publishes a standard for sharing those tracking events between organisations (EPCIS). These would run alongside HL7 v2 and FHIR rather than replace them: the train timetable and the wagon tracking are different jobs.

Picture the specimen itself as a wagon. It's labelled the same way wherever it goes: its type and the body site it came from are coded in SNOMED CT, and it carries a GS1 barcode. That barcode is the same identifier the messages use, whether the wagon is being pulled by FHIR (`Specimen.identifier`) or by HL7 v2 (the `SPM` segment). The wagon can move between hospitals and labs, and none of them needs to know how any of the others records it internally. They only need to read the label.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="specimen_wagon.svg" alt="The specimen wagon"/>
<br clear="all"/>
<p class="figureTitle">The specimen wagon</p>

#### Station announcements

The network doesn't only carry orders and reports. It can also tell people what's happening: the specimen has been dispatched, the specimen has arrived, the order has been received, the test is complete.

That's the station announcement: "The train now arriving at platform 1 is the 10:15 from Leeds." The announcement doesn't carry any passengers. It just tells the people waiting that something has happened, so they can act on it. Technically, we call these event notifications.

They matter more than they sound. Without them, people fill the gap by phone. In children's cancer care in the North West, for example, a community nurse may phone the treatment centre to say a blood result has been sent and check it has arrived. Multiply that by every specimen and every order, and you have a lot of calls asking "has it arrived yet?"

Events come from the same places as the rest of the traffic. A GS1 scan at a handover can announce that a specimen has been dispatched or has arrived. The lab's LIMS can announce that an order has been received or a report is complete. NHS England already runs a national public address system for some of this, the Multicast Notification Service, which publishes genomic order events. A regional network will need more general announcements too, so every station on the line hears about the trains that concern it.

As with everything else, the announcements only work if everyone uses the same words. "Arrived" has to mean the same thing at every station.

The most useful announcements are often the unwelcome ones: "The 10:15 to Leeds has been cancelled", or "This service is being diverted via Huddersfield". Orders have their own versions:

- **Cancellation:** the lab has rejected the order because of a problem with the sample. It may be unlabelled, the wrong tube, too small or damaged in transit, and a new sample is needed.
- **Diversion:** the lab has an operational problem, such as a broken analyser or a staffing gap, so it can't fulfil the order and the test needs to go to another lab.

These are the announcements that most need to reach people quickly, because someone has to act: recollect a sample from the patient, or reroute the order. Today they're often missing from the existing network. A rejected sample might be noticed only when a result fails to arrive, and a diversion is usually arranged by phone and email.

That's something a network can work on. Once the stations share a common set of announcements, a cancellation or a diversion can reach the right people as soon as it happens, not days later when someone asks where the result is.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="order_diversion_alder_hey.svg" alt="This service is being diverted"/>
<br clear="all"/>
<p class="figureTitle">This service is being diverted</p>

*An illustrative diversion: an order from Alder Hey for the Manchester lab can't be fulfilled, so it's rerouted to Leeds. Each step is announced to Alder Hey and the hub as it happens.*

#### What's already on our network

We aren't starting from nothing. Some of the network is already in place.

**The telegraph.** Victorian railways ran telegraph wires beside the track so signallers could see what was coming. We've built a link to Newcastle that does the same job: it monitors the network rather than carrying test requests. It uses FHIR Messaging, a more modern data standard, but it still works with our HL7 v2 messages and with NHS England's work. Modern trains run on old track in the same way.

**The national ticket office.** NHS England's Genomic Order Management Service is an online system for ordering genomic tests, rather like booking a through ticket. It isn't connected to our network yet, but we've already shown that its orders can be converted into our HL7 v2 messages and passed to a lab. When it connects, the track should fit.

> **See also:** [Diagnostic Integration Patterns: the Messaging Bridge between regional engines](exchange.html#9-messaging-bridge-joining-two-integration-engines) · [Diagnostic Integration Patterns: GOMS, national order entry](exchange.html#goms-national-order-entry)

#### Private owners, public rules

None of this is a new idea. Pathology has had a national lab-to-lab network for years. The National Pathology Exchange (NPEx), built by X-Lab in Leeds and now called Labgnostic, launched as a national NHS service in 2010. It lets laboratories send test requests and results to each other, whatever lab system each one uses, and much of the NHS already relies on it.

Privately run networks like this can, and should, be part of the system. The railways had the same arrangement. Many wagons weren't owned by the railway companies at all: collieries, quarries and merchants ran their own "private owner" wagons over the companies' lines. From 1887 the railway companies, through the Railway Clearing House, agreed standard specifications for how those wagons should be built. A private owner wagon that passed inspection and was registered with one railway company could then run on every company's lines without being inspected again.

That's the model I'd suggest for health data. I'm not arguing for privatising the network, or against private networks. I'm arguing that NHS organisations, as the customers and the people responsible for patients, should define the gauge. Suppliers and private networks then build to it, and a system that conforms once is accepted everywhere.

Today it tends to work the other way round. Exchange networks build a separate interface for each lab system, following each supplier's own version of HL7 v2. That's a private operator running a changeover station at every junction. It works, but every new connection costs the same effort again.

Some changeover at the junctions is fine. Trusts have their own integration engines, and they'll keep translating between their local systems and the network in their own sidings. The problem is when the main line itself has no common gauge, so every junction needs its own bespoke changeover, maintained by whoever runs the network.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="private_owner_junctions.svg" alt="Private owners, public rules"/>
<br clear="all"/>
<p class="figureTitle">Private owners, public rules</p>

*Today, a private network maintains a separate adapter for each lab system's own HL7 v2. With an NHS-defined gauge, private networks build to the rules once, and trust integration engines handle any local changeover.*

#### From a genomic network to a diagnostic network

This also points to something bigger. NPEx already connects pathology labs, and it was being developed to support genomic testing as early as 2018. Genomic orders often start in pathology: a tumour sample in a pathology lab can trigger a genomic test. Pathology and genomics share patients, specimens and much of the same data.

So perhaps the real goal isn't a genomic network at all, but a diagnostic network: one gauge for pathology and genomic orders and results, with networks like NPEx forming key routes on it. Imaging follows the same pattern of orders out and reports back, and so do clinical referrals, so the same line can carry them too. That's also how many of us are already organised, in regional diagnostic services that bring pathology and genomics together.

#### A Northern Powerhouse Rail for genomics

The government has committed to Northern Powerhouse Rail, a programme to improve east–west rail links across the North of England, with Manchester and Leeds at its heart.

I think a genomic version is achievable. Start with the Manchester–Leeds link, where tests already flow between the two big labs. Then extend it across the North and nationally, and through a tunnel to Europe.

#### The Transpennine Link (HS3)

The first piece of that line is now built. Northern Powerhouse Rail's planned Manchester–Leeds line is sometimes called HS3. Ours links the North West hub in Manchester with the North East and Yorkshire hub at Leeds.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="transpennine_link_hs3.svg" alt="The Transpennine Link (HS3)"/>
<br clear="all"/>
<p class="figureTitle">The Transpennine Link (HS3)</p>

Each region keeps its own network, its own stations and its own signalling. The link is a line between the two junctions. A test request from a North West hospital for a Leeds laboratory crosses it to Leeds and is delivered there like any local request, and the result comes back the same way. It works in the other direction too: Leeds sends us samples for whole genome sequencing and leukaemia monitoring, and gets its results back over the same line.

Nothing changes gauge on the way. Both hubs run the same agreed standard, so the link carries the request as it is, over a secure web connection, rather than converting it for each hospital and laboratory on the other side. That's what keeps it cheap: two junctions joined once, not every station in one region wired to every station in the other.

Adding the next region, or a link to NHS England's national service, is the same job again: one more line between junctions, and a change to each hub's routing table.

> **See also:** [Diagnostic Integration Patterns: the Messaging Bridge pattern](exchange.html#9-messaging-bridge-joining-two-integration-engines)

#### The Channel Tunnel

Genomic data also crosses borders, in both directions. We already receive test orders from abroad, including from Norway, and some of our genomic data is processed by a partner lab in Germany. So the network needs a Channel Tunnel.

Think of it as two services through the tunnel. An order from a Norwegian hospital comes in through the North West hub to the Manchester lab, just like an order from a local trust. Data from the Manchester lab goes out to the partner lab in Germany. If the gauge is the same on both sides, neither journey needs a changeover at the border.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="channel_tunnel_extension.svg" alt="Through the Channel Tunnel"/>
<br clear="all"/>
<p class="figureTitle">Through the Channel Tunnel</p>

The tunnel worked partly because British and French railways already used the same gauge. Agreeing the basics in advance made the hard engineering possible.

We've started small. We code specimen types using SNOMED CT value sets in both HL7 v2 and FHIR. That gives us a route to European standards, including the European Health Data Space (EHDS), which came into force in March 2025. The UK isn't bound by the EHDS, but suppliers sell into both markets and genomic work already crosses borders, so aligning early costs little.

The northern line and the tunnel need to fit alongside NHS England's national work, but they aren't the same thing, so it's worth being clear about the difference.

#### Depots and yards: where the UGR fits

This network shouldn't be confused with the Unified Genomic Record (UGR), which is part of NHS England's Single Patient Record.

In railway terms, the network is the running line. Its job is moving lab orders and reports between providers, while the work is in progress: from the hospital that requests a test, to the hub, to the lab, and back again.

The UGR is a depot or yard. It's where data arrives and is kept. Copies of reports, in particular, will leave the network and be delivered to the UGR, and from there they become part of the Single Patient Record. Regional shared care records work the same way: they're yards too. Whether a yard is built on IHE XDS or something else, data reaches it as HL7 v2, FHIR or other payloads, carried in on the same lines.

So the two aren't competing. A yard is only as full as the lines that serve it, which makes this network critical to the UGR: it's how a lot of the data gets there.

It also answers a question that comes up again and again in discussions about the Single Patient Record: "write-back", getting information back into the systems clinicians actually use. The Single Patient Record isn't supporting it. But write-back is effectively what this network already does. The order and report interactions between a hospital's systems and the lab's LIMS are the write-back: the report arrives in the hospital's own record. The UGR is populated with copies of those same messages.

So the running line carries the original traffic, and the yards receive copies. Build the line, and you get both.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="running_lines_and_yards.svg" alt="Running lines and yards"/>
<br clear="all"/>
<p class="figureTitle">Running lines and yards</p>

*The network carries orders from the hospital to the lab's LIMS, and reports back into the hospital's systems: that return journey is the write-back. Copies of reports run into yards such as the UGR and regional shared care records, which feed the Single Patient Record.*

Regional workflow networks like this sit outside the scope of the UGR and the Single Patient Record. Someone else has to build them.

> **See also:** [Diagnostic Integration Patterns: the Single Patient Record (UGR)](exchange.html#single-patient-record-ugr) · [Diagnostic Integration Patterns: the Single Patient Record (UGR)](exchange.html#single-patient-record-ugr)

#### Emergency nationalisation of the network: COVID-19

This isn't theoretical. During the COVID-19 pandemic, something very like this network was built in weeks.

Results from COVID-19 tests, run in labs right across the country, had to reach patients, GPs and the national Test and Trace programme. In 2020, X-Lab was contracted to connect up to 45 NHS labs to NPEx for COVID-19 testing, and NHS Digital contracted it to provide messaging between pathology labs so that test requests and results could be handled digitally. Commercial labs reported their results back over the same network.

From there, results reached a national yard, and were made available again through a national FHIR API for a patient's COVID-19 test history. That's what sat behind the test results in the NHS App and the NHS COVID Pass.

Many of those labs were running the same kinds of analysers and test kits used in genomic labs today. Results from many labs, on one network, delivered into a national record and back out to patients, in weeks rather than years.

The railways have a precedent too. When war broke out in 1914, the government took control of the railways and ran the separate companies as a single system through the Railway Executive Committee. Strictly, it wasn't nationalisation: the companies kept their lines and their staff, and full nationalisation only came in 1948. The government set the rules and the companies ran to them. The pressure of a crisis forced everyone to work to the same rules, and the network delivered. The pandemic network was the same: private networks and commercial labs, working to rules set nationally.

The pandemic proved it can be done in the NHS. The question is whether we can do it without needing a crisis.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="covid_results_network.svg" alt="Emergency nationalisation: COVID-19 test results"/>
<br clear="all"/>
<p class="figureTitle">Emergency nationalisation: COVID-19 test results</p>

*During the pandemic, results from NHS and commercial labs travelled over one shared network into a national record, and back out to patients through a FHIR API.*

##### COVID-19 vaccinations: the same pattern

COVID-19 vaccinations show the same pattern, and for me this one started years earlier. Before the pandemic, I wrote a child immunisation export for one of the main GP system suppliers. It was a simple CSV file, and each row carried roughly what an HL7 v2 `VXU_V04` vaccination message would: NHS Number, date of birth, a Read code for the vaccine, the batch number and sometimes a local drug code. Steam haulage, but it moved the load.

The version used for COVID-19 was also CSV, delivered over NHS England's MESH (Message Exchange for Social Care and Health). MESH does part of the network's job: it moves files between organisations. This time, though, the CSV was modelled on the [UK Core Immunization profile](https://simplifier.net/guide/uk-core-implementation-guide/Home/ProfilesandExtensions/ProfileUKCore-Immunization), and it used some of the gauge described in this article: the performer, for example, was identified by its ODS code.

Those CSV files were the trains. They were unloaded into analytic databases that already existed, which became the national yard, and the data was made available again through a FHIR RESTful API. I worked on that too, including checking how it lined up with early versions of the [HL7 Europe Immunization profile](https://build.fhir.org/ig/hl7-eu/eps/en/StructureDefinition-immunization-obl-eu-eps.html).

One thing stood out: a break of gauge in the codes. UK Core used the vaccine code differently from both the early GP extract and the European profile. Roughly:

| What's coded | UK Core | HL7 Europe | Early GP extract |
|---|---|---|---|
| The product given: a dm+d (SNOMED CT) drug code | `Immunization.vaccineCode` | `Immunization.extension[administeredProduct]` | Drug code |
| The vaccination, e.g. the SNOMED CT code for a first COVID-19 vaccination | `Immunization.extension[vaccinationProcedure]` | `Immunization.vaccineCode` | Vaccine (Read code) |
{:.grid}

The same field name carries a different meaning, so a wagon read at face value goes to the wrong siding. It's a small example of why agreeing the gauge with Europe early costs less than mapping later, as in [the Channel Tunnel](#the-channel-tunnel) section above.

Although this is about immunisations rather than diagnostics, the same parts of the network are all there: CSV as the locomotive, MESH as the line, ODS codes and SNOMED CT as the gauge, a national yard, and a FHIR API taking the data back out again.

##### Through the tunnel: the NHS COVID Pass

The two lines met again at the NHS COVID Pass. It drew on both national FHIR APIs, test results and vaccinations, and combined them into a signed 2D barcode: a QR code in the NHS App or on paper.

That barcode then went through the Channel Tunnel. It followed the EU Digital COVID Certificate format, and in October 2021 the European Commission recognised the NHS COVID Pass as equivalent to its own certificate, and connected the UK to the EU system. A verifier app at a European border or venue could read an English pass the same way as one issued in France or Germany, and check its signature against keys shared through the EU gateway. That's the private owner wagon again: built to an agreed specification, accepted once, then accepted on every line.

The barcode also got round the vaccine code break of gauge. The European certificate carries the vaccine type and the product given as separate items, much as the HL7 Europe profile does. The UK Core codes were mapped to that once, when the barcode was made, so the difference never had to cross the border: Europe only ever saw its own gauge.

<img style="float:none;display:block;max-width:100%;padding:3px;" src="covid_pass_tunnel.svg" alt="Through the tunnel: the NHS COVID Pass"/>
<br clear="all"/>
<p class="figureTitle">Through the tunnel: the NHS COVID Pass</p>

*Test results arrive from the labs as HL7 v2/v3 over NPEx, and vaccinations as CSV over MESH into existing analytic databases. Both come back out through national FHIR APIs and combine into one signed QR code. Built to the EU Digital COVID Certificate format, with UK Core codes mapped to EU codes when it's made, it's read across Europe without a changeover at the border.*

#### The hard part isn't the track

Building this might sound like a lot of work. Technically, it mostly isn't. We don't need to rebuild every system; we need to do just enough to form a network: agree how each field is used, which codes to send, and how messages are routed. That's achievable.

The hard part is getting NHS organisations to agree.

We can't wait for NHS England to do this: it sees this as delegated work. We can't wait for suppliers either. Suppliers could build it, but they build what their customers ask for, so NHS organisations need to ask first.

That's exactly the position the railway companies were in in 1842. No one was going to impose a solution on them, so they formed the Clearing House themselves, agreed the rules, and only then did the network really work.

#### Who forms the clearing house?

So here's my question to NHS genomic and pathology labs, hospital trusts, regional diagnostic services and informatics teams: will you help set up a clearing house for diagnostic data?

It doesn't need to be grand. A group of NHS organisations that agree how they use the standards they already have, write it down, and then ask their suppliers and network providers to build to it together.

The track is mostly laid. We just need to agree the gauge.

---

*#Genomics #Pathology #Interoperability #HL7 #FHIR #openEHR #GA4GH #SNOMEDCT #GS1 #EHDS #NHS #DigitalHealth*

---

### The analogy at a glance

| Railway | Genomic testing |
|---|---|
| Local lines and stations | NHS Trusts sending orders |
| Junction / interchange | Regional hub |
| Main line between cities | Routes to specialist labs (Manchester, Leeds) |
| Track gauge, driving on the left | HL7 v2 and how it's used locally |
| Break of gauge at Gloucester (1844) | Small HL7 v2 differences that stop messages flowing |
| Railway companies | NHS organisations |
| Railway Clearing House (1842), set up by the companies | NHS organisations agreeing shared rules, then asking suppliers to build them |
| Gauge Act (1846) | A mandated national standard |
| One load, carried by different locomotives | One genomic report in openEHR, FHIR Genomics Reporting or HL7 v2 |
| The gauge (track standard) | A diagnostic core (HL7 Europe Laboratory Report and Core, EHDS-aligned) plus NHS data elements, defined once |
| Steam, diesel and electric locomotives | CSV, HL7 v2 and FHIR: different formats running on the same agreed codes and rules |
| Changing locomotives / bi-mode trains | An integration engine converting between formats without changing the payload |
| Railway time: one clock for the whole network (GWR 1840, RCH 1847) | Network-level standards on top of HL7 v2 and FHIR: IHE LTW for pathology and genomics, IHE RAD SWF.b for imaging |
| RCH handbook of stations: the traffic each station accepts | A directory service: which tests each GLH and LIMS accepts, for which areas, and how to reach it (FHIR, IHE mCSD, ODS) |
| Signal box setting the route from the train's destination | The hub routing each order to the right LIMS automatically, by looking up the test code and the requesting organisation |
| Numbered timetable notices, passed on wherever two lines meet | Gossip: each hub publishes its own numbered, signed set of Endpoints, and every hub passes on every set it holds, with no central register |
| A new station served, or a train no longer stopping | A hospital or lab connection added, or suspended, in one region, known across the network within minutes |
| A company's seal on its notice | The set's digital signature: a hub passing it on can't change it |
| Silence on the line | The heartbeat: a region whose hub stops confirming its set is flagged as possibly down |
| Telegraph beside the line | Newcastle monitoring route |
| Station announcements ("now arriving at platform 1") | Event notifications: specimen dispatched or arrived, order received, order complete |
| Cancellations and diversions | Order rejected because of a sample problem (recollect); order diverted to another lab because of an operational problem |
| A labelled wagon, readable at every station | A specimen with SNOMED CT type and body site and a GS1 barcode matching FHIR `Specimen.identifier` and HL7 v2 `SPM-2` |
| A wagon's label routing it to the right siding in the yard | LOINC-coded results carried by HL7 v2 or FHIR, and matched to openEHR archetypes bound to the same codes |
| Colliery or mill loading freight into standard wagons | Analysis pipelines producing GA4GH outputs (VCF, VRS, Phenopackets), loaded into HL7 v2 or FHIR for transport |
| Number takers recording wagons at junctions | GS1 barcodes, location numbers and scan events tracking specimens at each handover |
| Through ticket / ticket office | Genomic Order Management Service |
| Channel Tunnel | Cross-border genomic data (e.g. a partner lab in Germany) and European standards (EHDS), starting with SNOMED CT specimen types |
| Private owner wagons built to RCH specifications (1887) | Private exchange networks such as NPEx/Labgnostic, building to NHS-defined standards |
| Registered once, accepted on every line | Conformance tested once, accepted across the network |
| From one railway to a national network | From a genomic network to a diagnostic network (pathology and genomics) |
| Running lines | The network: lab orders and reports moving between providers while work is in progress |
| Depots and yards | Data repositories: the UGR (part of the Single Patient Record) and regional shared care records such as IHE XDS |
| Clearing House clerks working from copies of the records, never handling the trains | Data engineering: central registers (NDRS, FDP, OMOP) that take copies from the clinical repositories, separate from the software engineering that runs the network and the depots |
| The specification a wagon is built to | A data contract: FHIR profiles, HL7 v2 conformance profiles, openEHR archetypes |
| Return journey on the running line | Write-back: reports from the lab's LIMS into the hospital's systems (not supported by the Single Patient Record) |
| Railways run as one system in wartime (Railway Executive Committee, 1914) | COVID-19 results flowing from many labs over NPEx to a national record and back to patients via FHIR (NHS COVID Pass); COVID-19 vaccinations as CSV over MESH, modelled on UK Core, into a national record and out through a FHIR API |
| A through train crossing the Channel Tunnel without a change of gauge | The NHS COVID Pass: test results and vaccinations combined into a signed QR code in the EU Digital COVID Certificate format, accepted across Europe |
| Northern Powerhouse Rail | A Manchester–Leeds genomic network, extended nationally |
| The Transpennine Link (HS3), Manchester to Leeds | The Messaging Bridge between the North West and NE&Y hubs: orders, results and updates crossing as FHIR Messages over HTTPS, with no change of gauge |
{:.grid}

The table can go at the end of the article if wanted; LinkedIn articles don't support tables, so paste it as an image or a list.

### Fact sources

- Midland Hotel: https://en.wikipedia.org/wiki/Midland_Hotel,_Manchester
- Liverpool and Manchester Railway: Act of Parliament (royal assent 5 May 1826), construction began 1826, opened 15 September 1830, the first inter-city passenger railway; Manchester terminus at Liverpool Road, now part of the Science and Industry Museum: https://en.wikipedia.org/wiki/Liverpool_and_Manchester_Railway ; https://liverpoolmuseums.org.uk/stories/opening-of-liverpool-and-manchester-railway ; https://www.thegazette.co.uk/all-notices/content/100741
- Railway Clearing House: https://en.wikipedia.org/wiki/Railway_Clearing_House ; Bagwell, *The Railway Clearing House in the British Economy 1842–1922* (1968)
- Break of gauge at Gloucester (1844) and Gauge Act 1846: https://collection.sciencemuseumgroup.org.uk/objects/co419665/coloured-engraving-changing-gauge-at-gloucester-engraved-by-w-j-linton ; https://steam-museum.org.uk/?p=2482
- Bi-mode trains (e.g. Hitachi Class 800) switch between electric and diesel power: https://en.wikipedia.org/wiki/British_Rail_Class_800
- Railway time: Great Western Railway adopted London (Greenwich) time in 1840; Railway Clearing House recommended GMT for all railways on 22 September 1847; legal time from the Statutes (Definition of Time) Act 1880. Bristol local time was about ten minutes behind London: https://en.wikipedia.org/wiki/Railway_time ; https://www.networkrail.co.uk/stories/180-years-of-railway-time/
- Railway Clearing House handbooks of stations (from the 1860s to 1956), showing the traffic each station could handle and its maximum crane power: https://en.wikipedia.org/wiki/Official_Handbook_of_Stations ; The National Archives RAIL 1087: https://beta.nationalarchives.gov.uk/catalogue/id/C13245
- IHE Mobile Care Services Discovery (mCSD): https://profiles.ihe.net/ITI/mCSD/volume-1.html
- Railway Clearing House number takers recorded wagon movements at junctions: Bagwell (1968), chapter 8 'The Number Takers'; https://www.one-place-studies.org/?p=8911
- GS1 and Scan4Safety in the NHS: https://scan4safety.nhs.uk/why-scan4safety/what-is-scan4safety/ ; https://www.gs1uk.org/industries/healthcare
- Leeds Teaching Hospitals tissue sample tracking (Scan4Safety case study): https://scan4safety.nhs.uk/resources/case-studies/
- NPEx / Labgnostic: national NHS service launched November 2010, developed by X-Lab (Leeds); Labgnostic was previously known as NPEx; interfaces built to LIMS vendors' HL7 specifications: https://www.thebusinessdesk.com/yorkshire/?p=583042 ; https://www.applytosupply.digitalmarketplace.service.gov.uk/g-cloud/services/739292878367056 ; NPEx genomics development (2018): https://medium.com/this-is-the-news/npex-from-strength-to-strength-3db7cf6a69f8
- RCH private owner wagon specifications (1887) and registration accepted on all companies' lines: https://igg.org.uk/rail/1-hist/hist-b.htm ; https://collection.sciencemuseumgroup.org.uk/objects/co8974618/private-owner-specification-for-15-ton-wagons
- COVID-19 NPEx contracts: DHSC, "Covid-19: Provision of NPEx connectivity to (up to 45) NHS Labs - XLab" (awarded 31 March 2020): https://www.contractsfinder.service.gov.uk/Notice/7eb32910-9776-4923-9517-292df5636283 ; NHS Digital £8m messaging between pathology labs for Test and Trace (pillars 2 and 3): https://www.contractsfinder.service.gov.uk/Notice/a7332f64-afbd-403c-9c9b-cb1e81d45ec8 ; https://pharmaphorum.com/news/nhs-digital-awards-8m-covid-record-contract-to-x-lab
- COVID-19 Test Results FHIR API (patient-facing, now deprecated): https://digital.nhs.uk/developer/api-catalogue/covid-19-test-results-fhir
- UK Core Immunization profile: https://simplifier.net/guide/uk-core-implementation-guide/Home/ProfilesandExtensions/ProfileUKCore-Immunization ; HL7 Europe Immunization profile (European Patient Summary build): https://build.fhir.org/ig/hl7-eu/eps/en/StructureDefinition-immunization-obl-eu-eps.html
- Railway Executive Committee (1914), not nationalisation; nationalisation under the Transport Act 1947: https://en.wikipedia.org/wiki/Railway_Executive_Committee ; https://discovery.nationalarchives.gov.uk/details/r/C1087 ; https://en.wikipedia.org/wiki/Railways_Act_1921
- NHS COVID Pass recognised as equivalent to the EU Digital COVID Certificate (Commission decision 28 October 2021, in force 29 October): https://www.eeas.europa.eu/delegations/armenia/eu-digital-covid-certificate-commission-adopts-equivalence-decisions-armenia-and-united-kingdom_en ; https://www.healthcareitnews.com/news/emea/nhs-covid-pass-recognised-equivalent-eu-certificate ; EU Digital COVID Certificate: https://commission.europa.eu/strategy-and-policy/coronavirus-response/safe-covid-19-vaccines-europeans/eu-digital-covid-certificate_en
- GA4GH standards (VCF, VRS, Phenopackets): https://www.ga4gh.org/ ; Rehm et al., GA4GH: International policies and standards for data sharing across genomic research and healthcare, Cell Genomics (2021): https://pmc.ncbi.nlm.nih.gov/articles/PMC8774288 ; Phenopackets FHIR IG: https://www.ga4gh.org/product/phenopackets/
- Broad gauge removed by 1892: https://en.wikipedia.org/wiki/Gauge_War
- Northern Powerhouse Rail plans (14 January 2026): https://www.gov.uk/government/news/north-west-to-benefit-from-multi-billion-pound-rail-investment
- HS2 Phase 2 cancellation: https://www.nao.org.uk/reports/northern-powerhouse-rail/
- EHDS Regulation (EU) 2025/327, in force 26 March 2025: https://health.ec.europa.eu/ehealth-digital-health-and-care/european-health-data-space_en
