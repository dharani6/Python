*** Settings ***
# A short description that appears in the Robot Framework report.
Documentation       My first GNS3 automtion test using Robot Framework.


*** Test Cases ***

# This test shows basic Robot Framework keywords and variable usage.
Verify Robot Framework Execution     # name of the test case

    # Write a message to the Robot Framework log.
    Log     Starting GNS3 autoamtion project

    # Save the text "R1" in the test variable ${router}.
    ${router}=   Set Variable     R1

    # Compare the variable with the expected value; fail if they differ.
    Should Be Equal    ${router}    R1

    # Log a final message and include the value stored in ${router}.
    Log    First test completed successfuly ${router}