# comment on #301

Add: the object stores its configuration tables, and the identity hash includes them (#293 and #309 assume a stored configuration, and #303's post-fit reporting guards on "the configuration hash excluding `outputs`"; no issue builds either); `opal_estimates()` and `opal_data_weights()` read it; `opal_update()` of data, parameters, map or bounds on a configured object is an error naming the verbs. The purpose and Hessian compression are per-build settings.
