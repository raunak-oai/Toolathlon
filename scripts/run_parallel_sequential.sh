# Some Configurations
TASK_IMAGE=lockon0927/toolathlon-task-image:1016beta # this is the image we use for parallel evaluation
DUMP_PATH="./dumps_finalexp" # you must have this ./ prefix or use absolute path
poste_configure_dovecot=true # or `false` if your Linux distribution does not need to configure Dovecot to allow plaintext auth
WROKERS=10

#### If you want to use the unified model provider, 
# but do not want to explicitly export these environment variables in your shell, 
# you can also uncomment these lines and set the values here
# ↓↓↓↓ uncomment these lines ↓↓↓↓
# TOOLATHLON_OPENAI_BASE_URL="xxx"
# TOOLATHLON_OPENAI_API_KEY="xxx"
# export TOOLATHLON_OPENAI_BASE_URL
# export TOOLATHLON_OPENAI_API_KEY

# Define the model provider list, using | to separate the model name and the provider
# See `utils/api_model/model_provider.py` for the available models and providers
MODEL_PROVIDER_LIST=(
    "galapagos-alpha|openai_stateful_responses"
    "macaroni-alpha|openai_stateful_responses"
    "gpt-5.2|openai_stateful_responses"
    "gpt-5.3-codex|openai_stateful_responses"
)

# Main Loop, you can set the number of attempts to run the same model with the same provider
RUN_DATE=$(date +%Y%m%d)

for attempt in {2..3}; do
    for model_provider in "${MODEL_PROVIDER_LIST[@]}"; do
        # Parse model name and provider
        MODEL_SHORT_NAME="${model_provider%%|*}"  # Extract left part up to first |
        PROVIDER="${model_provider##*|}"         # Extract right part after last |

        # replace "/" with "_" in MODEL_SHORT_NAME
        STORED_MODEL_SHORT_NAME=$(echo "$MODEL_SHORT_NAME" | sed 's|/|_|g')
        
        echo "Running $MODEL_SHORT_NAME with $PROVIDER, attempt $attempt ......"

        # replace "/" with "_" in MODEL_SHORT_NAME
        STORED_MODEL_SHORT_NAME=$(echo "$MODEL_SHORT_NAME" | sed 's|/|_|g')

        bash global_preparation/deploy_containers.sh $poste_configure_dovecot
        bash scripts/run_parallel.sh "$MODEL_SHORT_NAME" "$DUMP_PATH/${STORED_MODEL_SHORT_NAME}_${attempt}_${RUN_DATE}" "$PROVIDER" "$WROKERS" "$TASK_IMAGE"
    done
done