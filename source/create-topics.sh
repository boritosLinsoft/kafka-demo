#!/bin/bash

# Charger la configuration
source ./config.env

echo " Création des topics sur le cluster primaire..."

for topic in "${PRIMARY_TOPICS[@]}"; do
    
    echo "Création du topic: $topic"
  
    # Commande pour créer un topic (à adapter selon votre installation Kafka)
    kubectl exec -n source cluster-a-kafka-0 -- \
	/opt/kafka/bin/kafka-topics.sh \
	--bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
	--create \
	--topic $topic \
	--partitions 3 \
	--replication-factor 2 \
	--if-not-exists
    if [ $? -eq 0 ]; then
	    echo "✅ Topic $topic créé avec succès"
    else
	    echo "❌ Erreur création topic $topic"
    fi
done

echo " Vérification des topics créés..."

kubectl exec -n source cluster-a-kafka-0 -- \
	/opt/kafka/bin/kafka-topics.sh \
	--bootstrap-server $PRIMARY_BOOTSTRAP_SERVERS \
	--list
