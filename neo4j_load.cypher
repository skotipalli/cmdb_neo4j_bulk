
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Location) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Rack) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:ComputerSystem) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:NetworkDevice) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Storage) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Application) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Database) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Subnet) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:IPAddress) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Cluster) REQUIRE n.instance_id IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Document) REQUIRE n.instance_id IS UNIQUE;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Location.csv' AS row
MERGE (n:Location {instance_id: row.instance_id})
  SET n.name=row.name, n.type=row.type, n.city=row.city, n.country=row.country;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Rack.csv' AS row
MERGE (n:Rack {instance_id: row.instance_id})
  SET n.name=row.name, n.capacity_u=toInteger(row.capacity_u), n.power_zone=row.power_zone, n.cooling_zone=row.cooling_zone;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_ComputerSystem.csv' AS row
MERGE (n:ComputerSystem {instance_id: row.instance_id})
  SET n.name=row.name, n.make=row.make, n.model=row.model, n.height_u=toInteger(row.height_u), n.environment=row.environment, n.role=row.role, n.os=row.os;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_NetworkDevice.csv' AS row
MERGE (n:NetworkDevice {instance_id: row.instance_id})
  SET n.name=row.name, n.nd_type=row.nd_type, n.make=row.make, n.model=row.model, n.role=row.role;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Storage.csv' AS row
MERGE (n:Storage {instance_id: row.instance_id})
  SET n.name=row.name, n.vendor=row.vendor, n.model=row.model, n.st_type=row.st_type;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Application.csv' AS row
MERGE (n:Application {instance_id: row.instance_id})
  SET n.name=row.name, n.tier=row.tier, n.env=row.env, n.owner=row.owner;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Database.csv' AS row
MERGE (n:Database {instance_id: row.instance_id})
  SET n.name=row.name, n.engine=row.engine, n.version=row.version, n.env=row.env;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Subnet.csv' AS row
MERGE (n:Subnet {instance_id: row.instance_id})
  SET n.cidr=row.cidr, n.vlan=toInteger(row.vlan), n.purpose=row.purpose;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_IPAddress.csv' AS row
MERGE (n:IPAddress {instance_id: row.instance_id})
  SET n.address=row.address, n.hostname=row.hostname;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Cluster.csv' AS row
MERGE (n:Cluster {instance_id: row.instance_id})
  SET n.name=row.name, n.cl_type=row.cl_type, n.env=row.env;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/nodes_Document.csv' AS row
MERGE (n:Document {instance_id: row.instance_id})
  SET n.name=row.name, n.doctype=row.doctype, n.url=row.url;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_LOCATED_IN.csv' AS row
MATCH (a {instance_id: row.from_instance_id})
MATCH (b:Location {instance_id: row.to_instance_id})
MERGE (a)-[:LOCATED_IN]->(b);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_INSTALLED_IN.csv' AS row
MATCH (c {instance_id: row.from_instance_id})
MATCH (r:Rack {instance_id: row.to_instance_id})
MERGE (c)-[e:INSTALLED_IN]->(r)
  SET e.u_start=toInteger(row.u_start), e.u_end=toInteger(row.u_end), e.mount_side=row.mount_side;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_HAS_IP.csv' AS row
MATCH (c {instance_id: row.from_instance_id})
MATCH (ip:IPAddress {instance_id: row.to_instance_id})
MERGE (c)-[e:HAS_IP]->(ip)
  SET e.interface=row.interface;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_IN_SUBNET.csv' AS row
MATCH (ip:IPAddress {instance_id: row.from_instance_id})
MATCH (s:Subnet {instance_id: row.to_instance_id})
MERGE (ip)-[:IN_SUBNET]->(s);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_CONNECTS_TO.csv' AS row
MATCH (a {instance_id: row.from_instance_id})
MATCH (b:NetworkDevice {instance_id: row.to_instance_id})
MERGE (a)-[e:CONNECTS_TO]->(b)
  SET e.port_from=row.port_from, e.port_to=row.port_to, e.speed_gbps=toInteger(row.speed_gbps);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_RUNS_APP.csv' AS row
MATCH (cs:ComputerSystem {instance_id: row.from_instance_id})
MATCH (app:Application {instance_id: row.to_instance_id})
MERGE (cs)-[e:RUNS_APP]->(app)
  SET e.since=date(row.since);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_HOSTS_DB.csv' AS row
MATCH (cs:ComputerSystem {instance_id: row.from_instance_id})
MATCH (db:Database {instance_id: row.to_instance_id})
MERGE (cs)-[e:HOSTS_DB]->(db)
  SET e.since=date(row.since);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_DEPENDS_ON.csv' AS row
MATCH (a:Application {instance_id: row.from_instance_id})
MATCH (b:Database {instance_id: row.to_instance_id})
MERGE (a)-[e:DEPENDS_ON]->(b)
  SET e.dependency=row.dependency;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_PART_OF_CLUSTER.csv' AS row
MATCH (cs:ComputerSystem {instance_id: row.from_instance_id})
MATCH (cl:Cluster {instance_id: row.to_instance_id})
MERGE (cs)-[e:PART_OF_CLUSTER]->(cl)
  SET e.role=row.role;

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_BACKED_UP_BY.csv' AS row
MATCH (cs:ComputerSystem {instance_id: row.from_instance_id})
MATCH (st:Storage {instance_id: row.to_instance_id})
MERGE (cs)-[e:BACKED_UP_BY]->(st)
  SET e.policy=row.policy, e.rpo_minutes=toInteger(row.rpo_minutes);

LOAD CSV WITH HEADERS FROM 'file:///cmdb_neo4j_bulk/rel_ATTACHED_TO.csv' AS row
MATCH (doc:Document {instance_id: row.from_instance_id})
MATCH (ci {instance_id: row.to_instance_id})
MERGE (doc)-[e:ATTACHED_TO]->(ci)
  SET e.purpose=row.purpose;
