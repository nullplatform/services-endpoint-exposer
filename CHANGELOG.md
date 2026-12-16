# Changelog

## [2.2.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v2.2.0...v2.2.1) (2026-12-16)


### Bug Fixes

* **deps:** bump nullplatform/scopes/worker-bridge from 2.0.7 to 2.0.9 ([#74](https://github.com/nullplatform/services-endpoint-exposer/issues/74)) ([9e24b19](https://github.com/nullplatform/services-endpoint-exposer/commit/9e24b19fddf23af2e5b19f302aa6fc64f4a2a0d6))

## [2.2.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v2.1.1...v2.2.0) (2026-11-19)


### Features

* **package:** publish the service as a global package ([1c79ba8](https://github.com/nullplatform/services-endpoint-exposer/commit/1c79ba8cd2081746affea80bef063ff9f6e93092))
* **package:** publish the service as a global package ([e24b7f5](https://github.com/nullplatform/services-endpoint-exposer/commit/e24b7f55d9c12f4291f1c7718a7956d68d705a6c))


### Bug Fixes

* **override:** look up the installed package's exposer specification by default ([b8ced8b](https://github.com/nullplatform/services-endpoint-exposer/commit/b8ced8b191f3ccb297e9911f71b9a322ea96cfc9))
* **override:** look up the installed package's exposer specification by default ([6ccd50b](https://github.com/nullplatform/services-endpoint-exposer/commit/6ccd50bb969ea72701a8bf33be206c656609c2af))

## [2.1.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v2.1.0...v2.1.1) (2026-11-11)


### Bug Fixes

* read ':' the same way in HTTPRoutes and policies, and stop the build on a rejected path ([#68](https://github.com/nullplatform/services-endpoint-exposer/issues/68)) ([00d92b1](https://github.com/nullplatform/services-endpoint-exposer/commit/00d92b150ad1403d3bee3efba98314900cd92e44))

## [2.1.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v2.0.0...v2.1.0) (2026-11-10)


### Features

* **install:** require auth_type and export the agent's exposer env ([#66](https://github.com/nullplatform/services-endpoint-exposer/issues/66)) ([4e2473b](https://github.com/nullplatform/services-endpoint-exposer/commit/4e2473bae710c2d264470def72bef7dd0c85ab27))


### Bug Fixes

* **resolve_link_scope:** fail on an unreadable scope list instead of reporting no scope ([#62](https://github.com/nullplatform/services-endpoint-exposer/issues/62)) ([6aa892c](https://github.com/nullplatform/services-endpoint-exposer/commit/6aa892c02982f59187fa82083652531818df6c28))
* translate path parameters in AuthorizationPolicy paths ([#63](https://github.com/nullplatform/services-endpoint-exposer/issues/63)) ([f56b684](https://github.com/nullplatform/services-endpoint-exposer/commit/f56b68424af43da885ab8c121436282107e279c9))

## [2.0.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.1.1...v2.0.0) (2026-11-09)


### ⚠ BREAKING CHANGES

* the agent needs cluster-wide list on services and httproutes and cluster-wide delete on httproutes. With a namespaced Role, link create/update, domain service create/delete and legacy service delete now fail.

### Features

* route to apps in their own namespaces ([#58](https://github.com/nullplatform/services-endpoint-exposer/issues/58)) ([5044189](https://github.com/nullplatform/services-endpoint-exposer/commit/504418997f7fde8dd893b0eefbbd0d793a531737))

## [1.1.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.1.0...v1.1.1) (2026-11-02)


### Bug Fixes

* **deps:** bump nullplatform/scopes/worker-bridge from 2.0.6 to 2.0.7 ([#56](https://github.com/nullplatform/services-endpoint-exposer/issues/56)) ([e9f588c](https://github.com/nullplatform/services-endpoint-exposer/commit/e9f588c3b7c97b729aa8f1329d659c1547046510))

## [1.1.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.5...v1.1.0) (2026-10-27)


### Features

* expose application routes through links on a service-owned domain ([a4bad73](https://github.com/nullplatform/services-endpoint-exposer/commit/a4bad734e19c56685ca0b0299a0cdf6d24e84b0e))

## [1.0.5](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.4...v1.0.5) (2026-10-27)


### Bug Fixes

* delete HTTPRoutes before policies; count root-namespace policies ([5fbb970](https://github.com/nullplatform/services-endpoint-exposer/commit/5fbb970005357fe3b327fa7903ae1509512fd512))
* deploy sync lists services with the flags the agent's np supports ([6dbc6b2](https://github.com/nullplatform/services-endpoint-exposer/commit/6dbc6b26a3efa9c8f1e0a833171ebd85f9fe0386))
* deploy sync updates the right exposers and backends ([16b2560](https://github.com/nullplatform/services-endpoint-exposer/commit/16b25607d2417087fadd651a25424824b63444c6))
* don't block the rest of the gateway; delete removes HTTPRoutes ([0fe42ed](https://github.com/nullplatform/services-endpoint-exposer/commit/0fe42ed0c5f7c54c227866701f83b10af1a6f008))
* endpoint exposer stops blocking other apps on the gateway ([#37](https://github.com/nullplatform/services-endpoint-exposer/issues/37) on main) ([679f26b](https://github.com/nullplatform/services-endpoint-exposer/commit/679f26b33c05601944f9b7bb20eea34fcfe04daf))
* keep the gateway baseline with AUTH_TYPE=none ([9dc1f14](https://github.com/nullplatform/services-endpoint-exposer/commit/9dc1f1447ae708d7d14e48f1af7cf21546472272))
* update AUTH_TYPE=none policies in place ([cb537f0](https://github.com/nullplatform/services-endpoint-exposer/commit/cb537f04bf77ba01cf07439156cad884ea2b61ed))
* update policies in place instead of deleting them first ([98b0f86](https://github.com/nullplatform/services-endpoint-exposer/commit/98b0f865823c0ce6585606ea9344ffb2c8a40797))

## [1.0.4](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.3...v1.0.4) (2026-10-26)


### Bug Fixes

* **deps:** bump nullplatform/scopes/worker-bridge from 2.0.3 to 2.0.6 ([8552950](https://github.com/nullplatform/services-endpoint-exposer/commit/85529504364bc5b0304bed514a98fd23e200a04c))
* **deps:** bump nullplatform/scopes/worker-bridge from 2.0.3 to 2.0.6 ([7be4311](https://github.com/nullplatform/services-endpoint-exposer/commit/7be43113ae594f50f149a1209e5e71c939ccea0d))

## [1.0.3](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.2...v1.0.3) (2026-10-19)


### Bug Fixes

* list Endpoint Exposer under Networking ([#47](https://github.com/nullplatform/services-endpoint-exposer/issues/47)) ([30c9416](https://github.com/nullplatform/services-endpoint-exposer/commit/30c9416f4e2d853b4a3ea7a8cc122bc4a66c82a4))

## [1.0.2](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.1...v1.0.2) (2026-10-19)


### Bug Fixes

* name the service Endpoint Exposer ([#45](https://github.com/nullplatform/services-endpoint-exposer/issues/45)) ([1ce2a4c](https://github.com/nullplatform/services-endpoint-exposer/commit/1ce2a4c304611251a0f2c265cebdb5bce8de4cac))

## [1.0.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v1.0.0...v1.0.1) (2026-10-16)


### Bug Fixes

* **deps:** bump nullplatform/scopes/worker-bridge from 2.0.1 to 2.0.3 ([#41](https://github.com/nullplatform/services-endpoint-exposer/issues/41)) ([68ea807](https://github.com/nullplatform/services-endpoint-exposer/commit/68ea8074b199ff6d5c321b136d1b0c78be5982a6))

## [1.0.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.6.0...v1.0.0) (2026-10-13)


### ⚠ BREAKING CHANGES

* AUTH_TYPE is no longer required. A missing or dropped AUTH_TYPE no longer fails the action: routes are exposed without auth. Set AUTH_TYPE explicitly on every agent that must enforce aws-cognito or aws-avp.

### Features

* add an ALL verb that matches any HTTP method ([185fd81](https://github.com/nullplatform/services-endpoint-exposer/commit/185fd81fb6efa324cb858a730d1df920d76d1816))
* add AUTH_TYPE=none to expose routes without authentication ([385d0d6](https://github.com/nullplatform/services-endpoint-exposer/commit/385d0d60f37870e5bdc65125f2650ee6a4a7d8b1))
* default AUTH_TYPE to none when unset ([c7cf84e](https://github.com/nullplatform/services-endpoint-exposer/commit/c7cf84ee764351e1b3ba7500592c357e6cf1d31f))
* expose routes without authentication (AUTH_TYPE=none) and add an ALL verb ([1785900](https://github.com/nullplatform/services-endpoint-exposer/commit/17859000c7b82c4624dd5284e6e6000282e523e3))


### Bug Fixes

* don't reopen protected services when AUTH_TYPE is unset ([0656dab](https://github.com/nullplatform/services-endpoint-exposer/commit/0656dab04c5bf0962fb14bb2423b4887e0d7e92b))

## [0.6.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.5.0...v0.6.0) (2026-10-07)


### Features

* forward the original JWT to backends behind the Istio gateway ([e296932](https://github.com/nullplatform/services-endpoint-exposer/commit/e2969326cdebabb056f1d49fb2281a2bda182697))
* forward the original JWT to backends behind the Istio gateway ([5985933](https://github.com/nullplatform/services-endpoint-exposer/commit/59859335ebb55f1a2f78e9d6b68de9fdd5af748d))

## [0.5.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.4.1...v0.5.0) (2026-10-06)


### Features

* run the worker image as a non-root user ([176c22a](https://github.com/nullplatform/services-endpoint-exposer/commit/176c22adfc4e1501bbae163dd1a7ba4b183251fc))
* run the worker image as a non-root user ([e3b48d9](https://github.com/nullplatform/services-endpoint-exposer/commit/e3b48d93b2a82d6585a37b43c36a01b6fee31dbe))

## [0.4.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.4.0...v0.4.1) (2026-10-01)


### Bug Fixes

* **deps:** bump nullplatform/scopes/worker-bridge from 1.1.1 to 2.0.1 ([5391cb7](https://github.com/nullplatform/services-endpoint-exposer/commit/5391cb7635418c826e5b276c46491561670fcea9))
* **deps:** bump nullplatform/scopes/worker-bridge from 1.1.1 to 2.0.1 ([54d4670](https://github.com/nullplatform/services-endpoint-exposer/commit/54d467054ff1d0705daebb74aa4d83cceabf90d9))

## [0.4.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.3.1...v0.4.0) (2026-09-18)


### Features

* dependabot for base image bumps ([cedaddc](https://github.com/nullplatform/services-endpoint-exposer/commit/cedaddc7211e78eafac567f8733e388e51146967))
* dependabot for base image bumps ([054faac](https://github.com/nullplatform/services-endpoint-exposer/commit/054faac1133779ff9183d8efd6b7298dca2edea4))


### Bug Fixes

* **ci:** auto-merge the release PR from workflow_run; Dependabot commits as fix(deps) ([c2fbe63](https://github.com/nullplatform/services-endpoint-exposer/commit/c2fbe63322ba05a5beac54d3f0868e69d82ae410))
* **deps:** bump nullplatform/scopes/worker-bridge from 1.0.0 to 1.1.1 ([0e5ac7d](https://github.com/nullplatform/services-endpoint-exposer/commit/0e5ac7d1bb893f1ea146215cdb454ca44f34dbaf))

## [0.3.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.3.0...v0.3.1) (2026-09-14)


### Bug Fixes

* **docker:** install yq-go for HTTPRoute manipulation ([7a276f8](https://github.com/nullplatform/services-endpoint-exposer/commit/7a276f8dfa17c7482bc1eebd10d9e982a8f72206))
* **docker:** install yq-go for HTTPRoute manipulation ([90a205e](https://github.com/nullplatform/services-endpoint-exposer/commit/90a205e50b3193f80c0674f347b3a4b1fb70930f))

## [0.3.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.2.3...v0.3.0) (2026-09-01)


### Features

* **ci:** build+push the worker image and register its artifact on release ([5d8bb6c](https://github.com/nullplatform/services-endpoint-exposer/commit/5d8bb6c0ad4fb390040f8b3ec8292f13dc242b9f))
* **ci:** build+push the worker image and register its artifact on release ([2cb16a0](https://github.com/nullplatform/services-endpoint-exposer/commit/2cb16a0608fd1bc591a54e624606139cf1a3b8a2))

## [0.2.3](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.2.2...v0.2.3) (2026-08-10)


### Bug Fixes

* **istio:** read context from NP_ACTION_CONTEXT in fetch_provider_data ([#13](https://github.com/nullplatform/services-endpoint-exposer/issues/13)) ([2657ddf](https://github.com/nullplatform/services-endpoint-exposer/commit/2657ddf3c938555e880367a1684df33b457eb6ee))

## [0.2.2](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.2.1...v0.2.2) (2026-08-10)


### Bug Fixes

* **istio:** normalize legacy string .method so the HTTPRoute is valid ([ab03ac7](https://github.com/nullplatform/services-endpoint-exposer/commit/ab03ac747abd122311d4f1fe0c94962c35befb51))
* **istio:** normalize legacy string `.method` so the HTTPRoute is valid ([e7e86c6](https://github.com/nullplatform/services-endpoint-exposer/commit/e7e86c6fbb93a73609a4cf4ae417e72b2ab196d0))
* **istio:** read context from NP_ACTION_CONTEXT + omit empty claim `when` ([#13](https://github.com/nullplatform/services-endpoint-exposer/issues/13)) ([0c1346b](https://github.com/nullplatform/services-endpoint-exposer/commit/0c1346bc3a84371594c918cc5a23cc3e611e4cd2))
* **istio:** read notification context from NP_ACTION_CONTEXT; omit empty claim when ([f6f205f](https://github.com/nullplatform/services-endpoint-exposer/commit/f6f205f2df1e8d84b3d641e6e17d97a69dac4e4d))

## [0.2.1](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.2.0...v0.2.1) (2026-07-13)


### Bug Fixes

* **istio:** allow reading Cognito JWT from a cookie ([2fb7f11](https://github.com/nullplatform/services-endpoint-exposer/commit/2fb7f119663ba0c1fd2c0ffb367112c9db4af91f))

## [0.2.0](https://github.com/nullplatform/services-endpoint-exposer/compare/v0.1.0...v0.2.0) (2026-07-08)


### Features

* **tofu:** add install and requirements/aws OpenTofu modules ([dfcf6ff](https://github.com/nullplatform/services-endpoint-exposer/commit/dfcf6ff4d9f1f3dc9fe1e8f70eff0b9331202807))

## [0.1.0](https://github.com/nullplatform/services-endpoint-exposer/compare/0.0.1...v0.1.0) (2026-07-06)


### Features

* endpoint exposer v2 - Istio HTTPRoute with Cognito/AVP auth ([dd5e6f4](https://github.com/nullplatform/services-endpoint-exposer/commit/dd5e6f423b16dc1dd0b2548ee62de9e2c93582dd))
* **endpoint-exposer:** initial implementation ([4c10445](https://github.com/nullplatform/services-endpoint-exposer/commit/4c10445643f012b35721b4d07266a917fb4eca77))


### Bug Fixes

* **service-spec:** add visibility dropdown, scope description, and groups pills ([889fa98](https://github.com/nullplatform/services-endpoint-exposer/commit/889fa98578ca102e5b79ab5dc5af1254d47d8277))
* **service-spec:** fix asterisk indicators on Routes and Authorized Groups labels ([b70f5b7](https://github.com/nullplatform/services-endpoint-exposer/commit/b70f5b75cb51cc258769158459ab2f07234835eb))
* **service-spec:** fix asterisk indicators on Routes and Authorized Groups labels ([dfc03b7](https://github.com/nullplatform/services-endpoint-exposer/commit/dfc03b7b8c87fb95996dbcb957a7b0a8b3bff60a))
* **service-spec:** improve route form UX with scope description and groups pills ([98fda69](https://github.com/nullplatform/services-endpoint-exposer/commit/98fda69196d8139a6758edc17ce792621269dafa))
* **service-spec:** remove visibility field, revert scope enum to show all scopes ([3d9c641](https://github.com/nullplatform/services-endpoint-exposer/commit/3d9c6418e45c817603af2ae06ab39cc7fc9b7d2c))
* **service-spec:** try dynamic scope filtering by visibility form value ([e86ff54](https://github.com/nullplatform/services-endpoint-exposer/commit/e86ff54dbe48c7d5a4412f5062c0d1c252facfd8))
