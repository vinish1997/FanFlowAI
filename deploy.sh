#!/bin/bash
set -e

# Colors for terminal styling
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== FanFlow AI | FIFA World Cup 2026 Deployment Tool ===${NC}\n"

# Check if gcloud is installed
if ! command -v gcloud &> /dev/null
then
    echo -e "${RED}Error: gcloud CLI is not installed. Please install it first from https://cloud.google.com/sdk${NC}"
    exit 1
fi

# Ensure user is logged in
echo -e "${YELLOW}Step 1: Checking authentication status...${NC}"
ACTIVE_ACCOUNT=$(gcloud config get-value account 2>/dev/null || true)

if [ -z "$ACTIVE_ACCOUNT" ] || [ "$ACTIVE_ACCOUNT" = "(unset)" ]; then
    echo -e "${YELLOW}No active account found. Prompting browser login...${NC}"
    gcloud auth login
else
    echo -e "${GREEN}Authenticated as: $ACTIVE_ACCOUNT${NC}"
fi

# Get GCP Project
echo -e "\n${YELLOW}Step 2: Checking Google Cloud Project...${NC}"
PROJECT_ID=$(gcloud config get-value project 2>/dev/null || true)

if [ -z "$PROJECT_ID" ] || [ "$PROJECT_ID" = "(unset)" ]; then
    echo -e "${YELLOW}No GCP project is selected in current config. Listing your projects...${NC}"
    gcloud projects list
    
    echo -ne "\n${BLUE}Please enter the Project ID you wish to deploy to: ${NC}"
    read -r SELECTED_PROJECT
    
    if [ -z "$SELECTED_PROJECT" ]; then
        echo -e "${RED}Error: Project ID cannot be empty.${NC}"
        exit 1
    fi
    gcloud config set project "$SELECTED_PROJECT"
    PROJECT_ID=$SELECTED_PROJECT
else
    echo -e "${GREEN}Using active project: $PROJECT_ID${NC}"
fi

# Deploying to Cloud Run
echo -e "\n${YELLOW}Step 3: Deploying FanFlow AI to Google Cloud Run...${NC}"
echo -e "${BLUE}Note: We are using Cloud Build to package the application in the cloud, so you do not need Docker running locally.${NC}\n"

gcloud run deploy fanflow-ai \
  --source . \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars="GEMINI_API_KEY=${GEMINI_API_KEY}"

echo -e "\n${GREEN}✔ Deployment completed successfully!${NC}"
echo -e "${BLUE}You can access your live application from the Service URL printed above.${NC}"
