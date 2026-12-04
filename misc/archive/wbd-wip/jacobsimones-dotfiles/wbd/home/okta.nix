{ ... }:
{
  # NOTE: This came from the wizard, `gimme-aws-creds --action-configure`.
  # - `aws_rolename = all` refreshes credentials for all roles at once.
  #   Leave it blank to select a role interactively.
  # - `cred_profile = acc-role` builds the AWS profile name from the account
  #   and role name (`acc` uses just the account, and `role` uses just the
  #   role name). Some roles have the same name across different accounts, so
  #   using `acc-role` is best.
  # - `resolve_aws_alias = False` causes the AWS profile name to include the
  #   account ID instead of the account's alias.
  # - `include_path = False` prevents the AWS profile name from including the
  #   full path to the role (e.g., `/role/subrole` instead of just `subrole`).
  #   Our role names aren't structured as paths, so `False` is fine.
  # - `force_classic = False` is required, otherwise Okta will try to use the
  #   classic flow.
  # - Other fields containing information provided to the wizard:
  #   `okta_org_url`, `client_id`, `gimme_creds_server`, `app_url`,
  #   `write_aws_creds`, `aws_default_duration`, `open_browser`
  # - The remaining fields were added by the wizard but don't seem to do
  #   anything for this setup.
  #
  # It's more natural to set this up as a composition where
  # `DEFAULT -> dsc -> base` and `warner -> base`, but that leads to a weird
  # recursion error (https://github.com/Nike-Inc/gimme-aws-creds/issues/227;
  # open since 2020). So, using inheritance+overrides instead:
  home.file.".okta_aws_login_config".text = ''
    [DEFAULT]
    okta_org_url = https://sso.example.com
    okta_auth_server = 
    client_id = 0oa00000000000000000
    gimme_creds_server = appurl
    aws_appname = 
    aws_rolename = all
    write_aws_creds = True
    cred_profile = acc-role
    okta_username = 
    app_url = https://sso.example.com/home/amazon_aws/0oa00000000000000001/272
    resolve_aws_alias = False
    include_path = False
    preferred_mfa_type = 
    remember_device = n
    aws_default_duration = 36000
    output_format = 
    force_classic = False
    open_browser = True
    enable_keychain = y

    [dsc]
    inherits = DEFAULT

    [warnermedia]
    inherits = DEFAULT
    okta_org_url = https://example.okta.com
    app_url = https://example.okta.com/home/amazon_aws/0oa00000000000000002/272
  '';
}
