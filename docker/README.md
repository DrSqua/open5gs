Docker running example
===========================================
* Development
  
  `$ docker compose run dev`

* Run WebUI
  
  `$ docker-compose up webui`

* Test

  `$ docker compose run test`

* Test(ubuntu:focal)

  `$ TAG=focal docker compose run test`

* Development(fedora:latest)

  `$ DIST=fedora docker compose run dev`

* All Test with All Environment
  
  `$ ./check.sh`

* Runtime

  `$ docker compose run run`

For OpenSUSE Build Service Release
===========================================

* Build Package
  
  ```
  $ ./build-aux/git-version-gen . > .tarball-version
  $ dpkg-source -b .
  $ rm -f .tarball-version
  ```

* Get Release Key
  
  ```
  $ wget http://download.opensuse.org/repositories/home:/acetcom:/open5gs:/latest/xUbuntu_18.04/Release.key
  $ sudo apt-key add Release.key
  ```

* Setup Repository
  ```
  $ sudo sh -c "echo 'deb https://download.opensuse.org/repositories/home:/acetcom:/open5gs:/latest/xUbuntu_18.04/ ./' > /etc/apt/sources.list.d/open5gs-latest.list"
  $ sudo apt-get update
  ```
  
For Launchpad Release
===========================================

* Run Docker
  
  ```
  $ docker-compose run dev
  ```

* Setup Debian Environment

```
export DEBFULLNAME='Sukchan Lee'
export DEBEMAIL='acetcom@gmail.com'
```

* Transfer GPG key

```
  $ gpg --export-secret-keys --armor --output private.asc
  $ gpg --import private.asc
  $ gpg --export > public.asc
  $ gpg --import public.asc
  ```

* Version Change
  
  ```
  $ cat ./meson.build
  $ cat ./webui/package.json
  $ cat ./webui/package-lock.json
  $ cat ./docs/assets/webui/install
  ```

* New NF
  ```
  $ cat debian/control
  $ cat configs/systemd/open5gs-scpd.service.in
  $ cat configs/logrotate/open5gs.in
  $ cat configs/newsyslog/open5gs.conf.in
  ```

* Upload OpenBuildService
  
  ```
  $ dch -i
  $ meson subprojects download freeDiameter prometheus-client-c
  $ debuild -S -uc -us -d
  $ osc co home:acetcom:open5gs latest
  $ cd home\:acetcom\:open5gs/latest/
  $ cp ~/git/open5gs_1.0.0.* .
  $ osc ci -m "Update it"
  ```

* Upload LaunchPad
  
  ```
  $ dch -i
  $ meson subprojects download freeDiameter prometheus-client-c
  $ debuild -S -d
  $ dput ppa:open5gs/latest *.source.changes
  ```

* Tagging
  
  ```
  $ git tag v1.x.x -a
  ```

* Build package
  
  ```
  $ dpkg-buildpackage -d
  ```

GitLab container registry
-------------------------

Each branch or tag push builds the checked-out commit with tracing enabled
and publishes one image as `$CI_REGISTRY_IMAGE:$CI_COMMIT_SHA`. The project
needs its container registry enabled. The job runs rootless BuildKit on
the Kubernetes executor with `privileged = false`. The cluster must allow
unprivileged user namespaces and the mounts required by
[GitLab's rootless BuildKit setup](https://docs.gitlab.com/ci/docker/using_buildkit/#buildkit-rootless).
Check the node and pod security policies if setup fails with "operation
not permitted".
GitLab supplies the registry credentials. The default `.gitlab-ci.yml`
includes the job from `.gitlab-ci.yaml`.

To build locally from the repository root and check a daemon, run

```sh
docker build --tag open5gs:local --file docker/runtime/Dockerfile .
docker run --rm open5gs:local open5gs-smfd -v
```

The image contains the Open5GS network functions under `/opt/open5gs`.
It prints the AMF version by default. Override the command for each
workload, for example `open5gs-amfd -c /opt/open5gs/etc/open5gs/amf.yaml`.
Mount deployment-specific configuration and keys in place of the sample files.
