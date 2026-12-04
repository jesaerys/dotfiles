{ ... }:

{
  home.file.".okta_aws_login_config".text = ''
    [DEFAULT]
    okta_org_url = https://sso.example.com
    okta_auth_server = 
    client_id = 0oa00000000000000000
    gimme_creds_server = appurl
    aws_appname = 
    aws_rolename = 
    write_aws_creds = True
    cred_profile = acc-role
    okta_username = jacob.simones@wbdcontractor.com
    app_url = https://sso.example.com/home/amazon_aws/0oa00000000000000001/272
    resolve_aws_alias = True
    include_path = True
    preferred_mfa_type = push
    remember_device = True
    aws_default_duration = 36000
    output_format = 
    force_classic = False
    open_browser = True
    enable_keychain = y
  '';
}
