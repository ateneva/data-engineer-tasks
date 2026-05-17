"""Convert GCS CSV files to newline-delimited JSON operator."""

import logging
import os
import tempfile
import uuid
from typing import Sequence

from airflow.models import BaseOperator
from airflow.providers.google.cloud.hooks.gcs import GCSHook


class ConvertToJSON(BaseOperator):
    """Operator to convert CSVs stored in GCS to newline-delimited JSON and write back to GCS."""

    template_fields: Sequence[str] = "source_gcs_prefix"

    # pylint: disable=R0913,R0917
    def __init__(
        self,
        gcp_conn_id: str,
        source_gcs_bucket: str,
        source_gcs_prefix: str,
        target_gcs_bucket: str,
        target_gcs_prefix: str,
        **kwargs,
    ):
        super().__init__(**kwargs)
        self.gcp_conn_id = gcp_conn_id
        self.source_gcs_bucket = source_gcs_bucket
        self.source_gcs_prefix = source_gcs_prefix
        self.target_gcs_bucket = target_gcs_bucket
        self.target_gcs_prefix = target_gcs_prefix

    def download_files_from_gcs(self):
        """
        Downloads a file from GCS using GCSHook
        :return: temp folder where the downloaded file is stored
        """
        gcs = GCSHook(gcp_conn_id=self.gcp_conn_id)
        blobs = gcs.list(
            self.source_gcs_bucket, prefix=self.source_gcs_prefix, delimiter="/"
        )
        logging.info("available files: %s", blobs)

        # download all identified files in temp directory
        downloads = []
        temp_folder = tempfile.mkdtemp()
        for file in blobs:
            file_object = self.source_gcs_prefix + file
            file_full_path = os.path.join(temp_folder, file)
            downloaded_file = gcs.download(self.gcs_bucket, file_object, file_full_path)
            downloads.append(downloaded_file)
            logging.info("%s files downloaded in %s", downloads, file_full_path)
        return temp_folder

    def write_to_gcs_file(self, temp_folder, file_name):
        """
        Uploads new line delimited json to GCS using GCSHook
        """

        unique_file_name = f"{file_name}_{uuid.uuid4()}.json"
        temp_file_name = f"{temp_folder}/{unique_file_name}"

        logging.info(
            "Uploading %s to GCS to %s/%s",
            temp_file_name,
            self.target_gcs_bucket,
            self.target_gcs_prefix,
        )
        hook = GCSHook(gcp_conn_id=self.gcp_conn_id)
        hook.upload(
            bucket_name=self.target_gcs_bucket,
            object_name=f"{self.target_gcs_prefix}/{unique_file_name}",
        )

    def execute(self, context):
        """
        Downloads a CSV file, converts it to JSON new line delimited and uploads it to GCS
        """
