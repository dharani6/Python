*** Settings ***
Documentation      Connceting to GNS3 routers R1 and R2 and verifying connectivity.
Library          Telnet

*** Variables ***
${R1_HOST}       localhost
${R1_PORT}       5004
${R1_PROMPT}     (?m)^R1#\\s*$


#This is a regular expression used to detect the R1 router prompt:

#(?m) enables multiline mode, allowing ^ and $ to match the beginning and end of each line.
#^ matches the start of a line.
#R1# matches the router prompt text:
#R1 is the router hostname.
# indicates privileged EXEC mode.
#\s* matches zero or more whitespace characters.
#$ matches the end of the line. * 



*** Test Cases ***
INT-001 Verify R1 Console Connection
    Open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Set Prompt    ${R1_PROMPT}    prompt_is_regexp=True    
    # Clear the initial console output
    Write Bare    \n
    ${output}=    Read Until Prompt
    Log    ${output}
    Should Contain    ${output}    R1#
    Close Connection

INT-002 verify show ip interface brief in R1
    Open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Set Prompt    ${R1_PROMPT}    prompt_is_regexp=True
    # Clear the initial console output
    Write     show ip interface brief
   
    Write Bare    \n
    ${output}=    Read Until Prompt      
    Log    ${output}
    # Disable CLI pagination
    Should Contain    ${output}    Interface
    Should Contain    ${output}    Port-channel1
    
   
    # Execute the command once and capture its response up to the router prompt.
    ${output}=    Execute Command    show ip interface brief    #strip_prompt=True

    Log    ${output}

    Should Contain       ${output}     Port-channel1
    Should Match Regexp  ${output}    (?im)^Port-channel1\\s+.*\\sup\\s+up\\s*$
    [Teardown]    Close Connection

INT-003 verify R1 interface status
    open Connection    ${R1_HOST}    port=${R1_PORT}    timeout=10 seconds
    Set Prompt    ${R1_PROMPT}    prompt_is_regexp=True
    Write   show ip interface brief \n
    ${output1}=    Read Until Prompt   
    Log    ${output1}
    Write Bare    show ip interface brief \n

    ${output2}=    Read Until Prompt
    Log    ${output2}
    Should Contain    ${output2}    Port-channel1
    Should Match Regexp  ${output2}    (?im)^Port-channel1\\s+.*\\sup\\s+up\\s*$
    [Teardown]    Close Connection

    

INT-004 Verify Router Interface
    Open Connection    localhost    port=5004
    Set Prompt    ${R1_PROMPT}     prompt_is_regexp=True
    Write    show ip interface brief
    ${output}=    Read Until Prompt
    Log    ${output}
    Should Contain    ${output}    GigabitEthernet
    [Teardown]    Close Connection
