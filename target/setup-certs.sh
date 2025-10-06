#!/bin/bash

source ./config.env

echo " Configuration des certificats TLS..."

# Vérifier les fichiers requis
if [[ ! -f "$CA_CERT_FILE" ]]; then

   echo "❌ Fichier CA certificate manquant: $CA_CERT_FILE"
   exit 1
fi

if [[ ! -f "$USER_CRT_FILE" ]]; then

   echo "❌ Fichier user certificate manquant: $USER_CRT_FILE"
   exit 1
fi

if [[ ! -f "$USER_KEY_FILE" ]]; then

   echo "❌ Fichier user key manquant: $USER_KEY_FILE"
   exit 1
fi

echo " Fichiers certificats trouvés:"
ls -la $CERTS_DIR/

# Créer le truststore JKS à partir du CA certificate
echo " Création du truststore JKS..."
keytool -import -trustcacerts -alias ca -file "$CA_CERT_FILE" \
    -keystore "$CERTS_DIR/truststore.jks" -storepass "$CA_PASSWORD" \
    -noprompt

# Si user.p12 n'existe pas, le créer à partir de user.crt et user.key
if [[ ! -f "$USER_P12_FILE" ]]; then
   echo " Création du keystore P12 à partir des certificats user..."
   openssl pkcs12 -export -in "$USER_CRT_FILE" -inkey "$USER_KEY_FILE" \
    -out "$USER_P12_FILE" -name "kafka-user" -passout "pass:$USER_PASSWORD"
else
   echo "✅ Keystore P12 existe déjà: $USER_P12_FILE"
fi

echo "✅ Certificats configurés:"
echo "   - Truststore: $CERTS_DIR/truststore.jks"
echo "   - Keystore: $USER_P12_FILE"
