Feature: SSH workspace inside AI Nestor's rootless Docker
  Scenario: Reject the outer daemon
    Given the Docker endpoint is not Nestor's rootless Unix socket
    When the operator starts the Nestor bridge
    Then no container is created on that endpoint

  Scenario: Distinguish an OCI failure from an SSH failure
    Given the nested runtime cannot mount /proc
    When the operator runs the Nestor preflight
    Then the minimal container exits with a runtime error before SSH starts

  Scenario: An authorized agent works in Nestor
    Given the preflight passed and the operator supplied an authorized public key
    When the agent connects to the SSH port on Nestor's loopback interface
    Then the agent can edit /workspaces/docker-ssh-bridge
    And Docker reports the same daemon ID as Nestor's rootless socket
    And only SSH is published and no Docker TCP proxy runs
    And recreating the bridge preserves the SSH host key
