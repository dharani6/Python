*** Settings ***
Documentation    Connect to GNS3 routers through Telnet
Library          Telnet

*** Variables ***
${R1_HOST}       localhost
${R1_PORT}       5004
${R2_HOST}       localhost
${R2_PORT}       5005

*** Test Cases ***
Verify Existing Port Channel On R2
    Open Connection    ${R2_HOST}    port=${R2_PORT}    timeout=10 seconds
    Set Prompt    R2#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show interfaces Port-channel1
    Log    R2 Port-channel1 output:\n${output}
    Should Contain    ${output}    Port-channel1 is up
    Close Connection

Verify Existing Port Channel On R1
    Open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Set Prompt    R1#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show interfaces Port-channel1
    Log    ${output}
    Should Contain    ${output}    Port-channel1 is up, line protocol is up
    Set Prompt    R1#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show adjacency port-channel1
    Log    ${output}
    Should Contain    ${output}    10.10.10.2
    Set Prompt    R1#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show protocols port-channel1
    Log    ${output}
    Should Contain    ${output}    Port-channel1 is up, line protocol is up
    Close Connection

Verify Existing Port Channel On R2
    Open Connection    ${R2_HOST}    port=${R2_PORT}    timeout=10 seconds
    Set Prompt    R2#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show interfaces Port-channel1
    Log    ${output}
    Should Contain    ${output}    Port-channel1 is up, line protocol is up
        
    Set Prompt    R2#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show adjacency port-channel1
    Log    ${output}
    Should Contain    ${output}    10.10.10.1
    Set Prompt    R2#
    Write Bare    \n
    Read
    ${output}=    Execute Command    show protocols port-channel1
    Log    ${output}
    Should Contain    ${output}    Port-channel1 is up, line protocol is up
    Close Connection

Create Port Channel 2 On R1
    Open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Set Prompt    R1#
    Write Bare    \n
    Read
    Write    configure terminal
    Read Until    (config)#
    Write    interface Port-channel2
    Read Until    (config-if)#
    Write    ip address 10.10.20.1 255.255.255.252
    Read Until    (config-if)#
    Write    no shutdown
    Read Until    (config-if)#
    Write    end
    ${output}=    Execute Command    show interfaces Port-channel2
    Log    ${output}
    Should Contain    ${output}    10.10.20.1
    Close Connection