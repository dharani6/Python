*** Settings ***
Documentation       Check the show commands on routers R1 and R2.
Library             RouterConnectionLibrary.py    WITH NAME    RouterConnections
Library             LacpLibrary.py
Library             show_command.py
Suite Setup         RouterConnections.Connect To Routers
Suite Teardown      RouterConnections.Disconnect From Routers

*** Test Cases ***
verify R1 show commands
    Verify Show Version    R1
    #verify show ip interface brief    R1
    #Verify show running-config    R1

#verify R2 show commands
 #
 #    Verify Show Version    R2    
    #Verify show ip interface brief    R2
    #Verify show running-config    R2