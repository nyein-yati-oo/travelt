import { supabase } from "@/integrations/supabase/client";

/**
 * Convert a storage path to a public URL via Supabase Storage API.
 * @param bucket - Storage bucket name (e.g., 'country-photos')
 * @param path - File path within the bucket (e.g., 'myanmar.jpg')
 * @returns Public URL string
 */
export const getPublicAssetUrl = (bucket: string, path: string): string => {
  const { data } = supabase.storage.from(bucket).getPublicUrl(path);
  return data.publicUrl;
};

/**
 * Parse a combined storage reference like "country-photos/myanmar.jpg"
 * into bucket + path and return the public URL.
 * @param storagePath - Combined path in format "bucket-name/file-path"
 * @returns Public URL string, or a placeholder if path is empty
 */
export const getAssetUrl = (storagePath: string | null | undefined): string => {
  if (!storagePath) return "/placeholder.svg";

  // Check if it's already a full URL (legacy data)
  if (storagePath.startsWith("http://") || storagePath.startsWith("https://")) {
    return storagePath;
  }

  // Split into bucket and path: "country-photos/myanmar.jpg" → bucket="country-photos", path="myanmar.jpg"
  const firstSlash = storagePath.indexOf("/");
  if (firstSlash === -1) return "/placeholder.svg";

  const bucket = storagePath.substring(0, firstSlash);
  const path = storagePath.substring(firstSlash + 1);

  return getPublicAssetUrl(bucket, path);
};
