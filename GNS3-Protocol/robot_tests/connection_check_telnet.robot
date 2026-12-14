*** Settings ***
Documentation    Connect to GNS3 routers through Telnet
Library          Telnet

*** Variables ***
${R1_HOST}       localhost
${R1_PORT}       5004
${R2_HOST}       localhost
${R2_PORT}       5005

*** Test Cases ***

Verify R1 Console Connection
    Open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Write Bare    \n
    ${output}=    Read
    Log    ${output}
    Should Contain    ${output}    R1#
    Close Connection

Verify R2 Console Connection
    Open Connection    ${R2_HOST}    port=${R2_PORT}    timeout=10 seconds
    Write Bare    \n
    ${output}=    Read
    Log    ${output}
    Should Contain    ${output}    R2#
    Close Connection