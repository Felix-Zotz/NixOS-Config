export ZSH_AI_PROVIDER=custom
export ZSH_AI_TRIGGER='# '
export ZSH_AI_COMMENT_HOOK=true

_zsh_ai_query_custom() {
  local query="${1-}"
  local endpoint="${ZSH_AI_LLAMA_URL:-http://127.0.0.1:8012/v1/chat/completions}"
  local model="Shell Command Completion"
  local system_prompt="You are a shell command generator. Output exactly one line: a single POSIX/bash command that accomplishes the user's request. No prose, no markdown fences, no explanation."
  local curl="@CURL@"
  local jq="@JQ@"

  if [[ -z "${query//[[:space:]]/}" ]]; then
    echo "Error: empty natural-language query"
    return 1
  fi

  local payload
  payload=$("$jq" -cn \
    --arg model "$model" \
    --arg system "$system_prompt" \
    --arg query "$query" \
    '{
      model: $model,
      messages: [
        { role: "system", content: $system },
        { role: "user", content: $query }
      ],
      temperature: 0,
      max_tokens: 64,
      repeat_penalty: 1.08,
      repeat_last_n: 64,
      stream: false
    }') || {
    echo "Error: failed to build llama.cpp request"
    return 1
  }

  local response
  if ! response=$("$curl" --fail --silent --show-error --max-time 60 \
    --header "Content-Type: application/json" \
    --data "$payload" \
    "$endpoint" 2>&1); then
    local first_error="${response%%$'\n'*}"
    echo "Error: llama.cpp request failed (is llama-cpp.service running?): $first_error"
    return 1
  fi

  local content
  content=$(printf '%s' "$response" | "$jq" -r '.choices[0].message.content // empty' 2>/dev/null)
  if [[ -z "$content" ]]; then
    local api_error
    api_error=$(printf '%s' "$response" | "$jq" -r '.error.message // empty' 2>/dev/null)
    if [[ -n "$api_error" ]]; then
      echo "Error: llama.cpp: $api_error"
    else
      echo "Error: llama.cpp returned no command"
    fi
    return 1
  fi

  content="${content//$'\r'/}"
  content="${content#"${content%%[![:space:]]*}"}"
  content="${content%"${content##*[![:space:]]}"}"

  if [[ "$content" == '```'* ]]; then
    content="${content#\`\`\`}"
    content="${content#*$'\n'}"
    content="${content%\`\`\`}"
    content="${content#"${content%%[![:space:]]*}"}"
    content="${content%"${content##*[![:space:]]}"}"
  fi

  local line first_line=""
  for line in "${(@f)content}"; do
    if [[ -n "${line//[[:space:]]/}" ]]; then
      first_line="$line"
      break
    fi
  done
  content="${first_line#"${first_line%%[![:space:]]*}"}"
  content="${content%"${content##*[![:space:]]}"}"
  content="${content#\$ }"
  content="${content#\`}"
  content="${content%\`}"

  if [[ -z "$content" ]]; then
    echo "Error: llama.cpp returned an empty command"
    return 1
  fi

  printf '%s' "$content"
}

source "@ZSH_AI_PLUGIN@"
