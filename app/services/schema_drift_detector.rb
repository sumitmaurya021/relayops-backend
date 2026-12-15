# frozen_string_literal: true

class SchemaDriftDetector
  def self.extract_keys(payload, prefix = "")
    return [] unless payload.is_a?(Hash)

    payload.each_with_object([]) do |(k, v), keys|
      escaped = k.to_s.gsub("\\", "\\\\\\\\").gsub(".", "\\.")
      path = prefix.empty? ? escaped : "#{prefix}.#{escaped}"
      keys << path
      keys.concat(extract_keys(v, path)) if v.is_a?(Hash)
    end.sort
  end

  def self.diff(baseline_keys:, current_payload:)
    current_keys = extract_keys(current_payload)
    {
      added: current_keys - baseline_keys,
      removed: baseline_keys - current_keys,
      drifted: (current_keys - baseline_keys).any? || (baseline_keys - current_keys).any?
    }
  end
end
