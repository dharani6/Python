
*** Settings ***
Library           Telnet
Library           String

Suite Setup       Connect To Routers
Suite Teardown    Close All Connections

*** Variables ***
${R1_HOST}        localhost
${R1_PORT}        5004
${R1_PROMPT}      R1#

${R2_HOST}        localhost
${R2_PORT}        5005
${R2_PROMPT}      R2#

${R1_IP}          10.10.10.1
${R2_IP}          10.10.10.2

*** Test Cases ***

dummy test: Verify R1 Command Execution
    Switch Connection    R1
    ${output}=    Execute Router Command    show ip interface brief
    Log    ${output}
    Should Contain    ${output}    Interface

dummy test: Verify R2 Command Execution
    Switch Connection    R2
    ${output}=    Execute Router Command    show ip interface brief
    Log    ${output}
    Should Contain    ${output}    Interface
TC001: Verify R1 Can Ping R2 And Learn ARP
    Switch Connection    R1
    ${ping_output}=    Execute Router Command    ping ${R2_IP}
    Log    R1 to R2 ping output:\n${ping_output}
    Should Contain    ${ping_output}    Success rate is 100 percent

    ${arp_output}=    Execute Router Command    show ip arp ${R2_IP}
    Log    R1 ARP table:\n${arp_output}
    Should Contain    ${arp_output}    ${R2_IP}
    Should Not Contain    ${arp_output}    Incomplete

TC002: Verify R2 Can Ping R1 And Learn ARP
    Switch Connection    R2
    ${ping_output}=    Execute Router Command    ping ${R1_IP}
    Log    R2 to R1 ping output:\n${ping_output}
    Should Contain    ${ping_output}    Success rate is 100 percent

    ${arp_output}=    Execute Router Command    show ip arp ${R1_IP}
    Log    R2 ARP table:\n${arp_output}
    Should Contain    ${arp_output}    ${R1_IP}
    Should Not Contain    ${arp_output}    Incomplete

*** Keywords ***
Connect To Routers
    FOR    ${alias}    ${port}    ${prompt}    IN
    ...    R1    ${R1_PORT}    ${R1_PROMPT}
    ...    R2    ${R2_PORT}    ${R2_PROMPT}
        Open Connection    localhost    port=${port}    alias=${alias}    prompt=${prompt}    timeout=20s
        Write Bare    \r\n
        Sleep    2s
        ${junk}=    Read                     # drain stale console buffer
        Write    end
        Read Until Prompt
        Write    terminal length 0           # disable --More-- paging
        Read Until Prompt
    END


Execute Router Command
    [Arguments]    ${command}
    ${stale}=    Read                        # clear leftovers before sending
    Write    ${command}
    ${output}=    Read Until Prompt
    Log    Command: ${command}\nOutput: ${output}
    RETURN    ${output}