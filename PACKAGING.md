# Packaging Guide for AppExchange

This guide provides detailed steps for creating and publishing your managed package.

## Quick Reference Commands

### Create Package Version
```bash
# Authenticate with Dev Hub
sf org login web --alias DevHub --set-default-dev-hub

# Create package version
sf package version create \
  --package "Customer Success Agent" \
  --installation-key-bypass \
  --wait 10 \
  --code-coverage
```

### Install Package for Testing
```bash
sf package install \
  --package "04tXXXXXXXXXXXXXXX" \
  --wait 10 \
  --publish-wait 10
```

### Check Package Version Status
```bash
sf package version report --package "04tXXXXXXXXXXXXXXX"
```

## Package Development Checklist

- [ ] Namespace registered in Namespace org
- [ ] Namespace updated in `sfdx-project.json`
- [ ] All components developed and tested
- [ ] All Apex classes have test classes
- [ ] Code coverage ≥ 75% (aim for ≥90%)
- [ ] Package created in Namespace org
- [ ] All components added to package
- [ ] Package version created successfully
- [ ] Package tested in clean scratch org
- [ ] Documentation prepared
- [ ] AppExchange listing created
- [ ] Security review submitted

## Troubleshooting

### Namespace Issues
- Namespace must be registered before creating package
- Namespace cannot be changed after registration
- Use lowercase, no spaces or special characters

### Code Coverage Issues
- Run tests: `sf apex run test --test-level RunLocalTests --code-coverage`
- Ensure all public classes have test classes
- Test classes must test both positive and negative scenarios

### Package Version Creation Failures
- Ensure Dev Hub is enabled
- Verify all dependencies are included
- Check for validation errors in your components
- Review package version creation logs

## Resources

- [Package Development Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_dev2gp.htm)
- [AppExchange Publishing Guide](https://developer.salesforce.com/docs/atlas.en-us.packagingGuide.meta/packagingGuide/)
- [Security Review Guide](https://developer.salesforce.com/docs/atlas.en-us.packagingGuide.meta/packagingGuide/security_review_submission_checklist.htm)

