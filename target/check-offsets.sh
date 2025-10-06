#!/bin/bash

source ./config.env

echo " VÉRIFICATION DES OFFSETS ET GROUPES..."

oc login -u admin -p redhat https://api.ocp4-mng.example.com:6443 > /dev/null
echo ""
echo " 1. Offsets sur le cluster PRIMAIRE:"
kubectl exec -n source cluster-a-kafka-0 -- \
	/opt/kafka/bin/kafka-consumer-groups.sh \
	--bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
	--group "$CONSUMER_GROUP" \
	--describe

oc login -u admin -p redhat https://api.ocp4.example.com:6443 > /dev/null

echo ""
echo " 2. Offsets sur le cluster DR:"
kubectl exec -n target cluster-b-kafka-0 -- \
	/opt/kafka/bin/kafka-consumer-groups.sh \
	--bootstrap-server $DR_BOOTSTRAP_SERVERS \
	--group "$CONSUMER_GROUP" \
	--describe

oc login -u admin -p redhat https://api.ocp4-mng.example.com:6443 > /dev/null

echo ""
echo " 3. Messages dans les topics (Primaire):"
for topic in "${TOPICS[@]}"; do
	count=$(kubectl exec -n source cluster-a-kafka-0 -- \
	/opt/kafka/bin/kafka-run-class.sh kafka.tools.GetOffsetShell \
	--bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
	--topic $topic \
	--time -1 | awk -F ":" '{sum += $3} END {print sum}')
	echo " Topic $topic: $count messages"
done

oc login -u admin -p redhat https://api.ocp4.example.com:6443 > /dev/null
echo ""
echo " 4. Messages dans les topics (DR):"
for topic in "${TOPICS[@]}"; do
    count=$(kubectl exec -n target cluster-b-kafka-0 -- \
    /opt/kafka/bin/kafka-run-class.sh kafka.tools.GetOffsetShell \
    --bootstrap-server $DR_BOOTSTRAP_SERVERS \
    --topic $topic \
    --time -1 | awk -F ":" '{sum += $3} END {print sum}')
    echo " Topic $topic: $count messages (DR)"
done
